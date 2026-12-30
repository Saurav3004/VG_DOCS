# frozen_string_literal: true

module Submissions
  module ImportList
    class Error < StandardError; end

    MAX_ROWS = ParseCsv::MAX_ROWS
    MAX_JSON_BYTES = 10.megabytes

    Result = Struct.new(:submissions, :skipped_duplicates, keyword_init: true)

    module_function

    def call(template:, user:, submissions_json:, params: {})
      submissions_attrs = sanitize(parse(submissions_json))
      validate!(template, submissions_attrs)

      submissions_attrs, skipped_duplicates = deduplicate(submissions_attrs)

      submissions = ApplicationRecord.transaction do
        template.lock!

        submissions_attrs, skipped_existing = exclude_existing(template, submissions_attrs)
        skipped_duplicates += skipped_existing

        if submissions_attrs.empty?
          raise Error, I18n.t('import_list.errors.no_new_recipients')
        end

        submissions_attrs, _, new_fields =
          NormalizeParamUtils.normalize_submissions_params!(submissions_attrs, template, add_fields: true)

        Submissions.create_from_submitters(
          template:,
          user:,
          source: :invite,
          submitters_order: params[:preserve_order] == '1' ? 'preserved' : 'random',
          submissions_attrs:,
          new_fields:,
          params:
        )
      end

      Result.new(submissions:, skipped_duplicates:)
    end

    def parse(submissions_json)
      raise Error, I18n.t('import_list.errors.invalid_json') if submissions_json.blank?

      if submissions_json.to_s.bytesize > MAX_JSON_BYTES
        raise Error, I18n.t('import_list.errors.json_too_large', size: MAX_JSON_BYTES / 1.megabyte)
      end

      data = JSON.parse(submissions_json.to_s)

      raise Error, I18n.t('import_list.errors.invalid_json') unless data.is_a?(Array)
      raise Error, I18n.t('import_list.errors.no_recipients') if data.empty?

      if data.size > MAX_ROWS
        raise Error, I18n.t('import_list.errors.too_many_rows', count: MAX_ROWS)
      end

      data
    rescue JSON::ParserError
      raise Error, I18n.t('import_list.errors.invalid_json')
    end

    def sanitize(data)
      data.map do |submission|
        raise Error, I18n.t('import_list.errors.invalid_json') unless submission.is_a?(Hash)

        submitters = submission['submitters']
        raise Error, I18n.t('import_list.errors.invalid_json') unless submitters.is_a?(Array)

        {
          name: sanitize_string(submission['name']),
          submitters: submitters.map { |submitter| sanitize_submitter(submitter) },
          variables: submission['variables'].is_a?(Hash) ? submission['variables'] : {}
        }.compact
      end
    end

    def sanitize_submitter(submitter)
      raise Error, I18n.t('import_list.errors.invalid_json') unless submitter.is_a?(Hash)

      fields = submitter['fields']
      fields = [] if fields.nil?
      raise Error, I18n.t('import_list.errors.invalid_json') unless fields.is_a?(Array)

      {
        uuid: sanitize_string(submitter['uuid']),
        role: sanitize_string(submitter['role']),
        name: sanitize_string(submitter['name']),
        email: sanitize_string(submitter['email']),
        phone: sanitize_string(submitter['phone']),
        external_id: sanitize_string(submitter['external_id']),
        fields: fields.filter_map do |field|
          next unless field.is_a?(Hash)

          {
            uuid: sanitize_string(field['uuid']),
            name: sanitize_string(field['name']),
            default_value: field['default_value'],
            readonly: field['readonly']
          }.compact
        end
      }.compact
    end

    def sanitize_string(value)
      return value if value.is_a?(String)
      return value.to_s if value.is_a?(Numeric)

      nil
    end

    def deduplicate(submissions_attrs)
      seen = {}
      skipped_duplicates = 0

      unique_attrs = submissions_attrs.each_with_object([]) do |submission, result|
        key = submission[:submitters].map do |submitter|
          [submitter[:uuid].to_s, submitter[:email].to_s.downcase]
        end.sort

        if seen[key]
          skipped_duplicates += 1
        else
          seen[key] = true
          result << submission
        end
      end

      [unique_attrs, skipped_duplicates]
    end

    def exclude_existing(template, submissions_attrs)
      emails = submissions_attrs.flat_map do |submission|
        submission[:submitters].filter_map { |submitter| submitter[:email].to_s.downcase.presence }
      end.uniq

      existing_email_sets = template.submissions.active.joins(:submitters)
                                    .where(submitters: { email: emails })
                                    .distinct
                                    .preload(:submitters)
                                    .map do |submission|
                                      submission.submitters.filter_map { |submitter| submitter.email&.downcase }.uniq.sort
                                    end

      unique_attrs = submissions_attrs.reject do |submission|
        recipient_emails = submission[:submitters].filter_map do |submitter|
          submitter[:email].to_s.downcase.presence
        end.uniq.sort

        existing_email_sets.any? { |existing_emails| (recipient_emails - existing_emails).empty? }
      end

      [unique_attrs, submissions_attrs.size - unique_attrs.size]
    end

    def validate!(template, submissions_attrs)
      template_submitters = template.submitters.index_by { |submitter| submitter['uuid'] }
      fields_by_submitter = template.fields.group_by { |field| field['submitter_uuid'] }

      submissions_attrs.each_with_index do |submission, index|
        row = index + 2
        submitters = submission[:submitters]

        if submitters.blank?
          raise Error, I18n.t('import_list.errors.no_recipients_in_row', row:)
        end

        if submitters.size > template.submitters.size
          raise Error, I18n.t('import_list.errors.too_many_submitters', row:)
        end

        uuids = submitters.filter_map { |submitter| submitter[:uuid].presence }

        if uuids.uniq.size != uuids.size
          raise Error, I18n.t('import_list.errors.duplicate_submitters', row:)
        end

        emails = submitters.map do |submitter|
          validate_submitter!(template_submitters, fields_by_submitter, submitter, row)
        end

        next unless template.preferences['validate_unique_submitters']

        if emails.uniq.size != emails.size
          raise Error, I18n.t('import_list.errors.duplicate_submitters', row:)
        end
      end
    end

    def validate_submitter!(template_submitters, fields_by_submitter, submitter, row)
      template_submitter = template_submitters[submitter[:uuid]]

      unless template_submitter
        raise Error, I18n.t('import_list.errors.unknown_submitter', row:)
      end

      role = template_submitter['name']
      email = submitter[:email].to_s.strip

      if email.blank?
        raise Error, I18n.t('import_list.errors.email_required', row:, role:)
      end

      unless email.length <= 254 && email.match?(User::VALIDATE_EMAIL_REGEXP)
        raise Error, I18n.t('import_list.errors.invalid_email', row:, role:, email:)
      end

      submitter[:email] = email

      validate_submitter_lengths!(submitter, row)
      validate_required_fields!(fields_by_submitter[submitter[:uuid]] || [], submitter, row, role)

      email.downcase
    end

    def validate_submitter_lengths!(submitter, row)
      {
        'name' => submitter[:name],
        'phone' => submitter[:phone],
        'external_id' => submitter[:external_id]
      }.each do |field, value|
        next if value.to_s.length <= 255

        raise Error, I18n.t('import_list.errors.value_too_long', row:, field:)
      end
    end

    def validate_required_fields!(fields, submitter, row, role)
      fields_by_name = fields.index_by { |field| field['name'].to_s.downcase }

      submitter[:fields].each do |field_attrs|
        field = fields_by_name[field_attrs[:name].to_s.downcase]

        next unless field && field['required']
        next if required_value_present?(field, field_attrs[:default_value])

        raise Error, I18n.t('import_list.errors.required_field', row:, role:, field: field['name'])
      end
    end

    def required_value_present?(field, value)
      return Submitters::NormalizeValues::TRUE_VALUES.include?(value) if field['type'] == 'checkbox'
      return value.strip.present? if value.is_a?(String)

      value.present?
    end
  end
end
