# frozen_string_literal: true

require 'csv'

module Submissions
  module ParseCsv
    class Error < StandardError; end

    MAX_FILE_SIZE = 5.megabytes
    MAX_ROWS = 1_000
    MAX_COLUMNS = 100

    module_function

    def call(file)
      validate_file!(file)

      content = normalize_encoding(file.read.to_s)

      raise Error, I18n.t('import_list.errors.empty_file') if content.strip.blank?
      raise Error, I18n.t('import_list.errors.invalid_encoding') if content.include?("\u0000")

      rows = CSV.parse(content)
      rows = rows.reject { |row| row.all? { |cell| cell.to_s.strip.blank? } }

      raise Error, I18n.t('import_list.errors.empty_file') if rows.blank?

      headers = normalize_headers(rows.shift)

      if headers.size > MAX_COLUMNS
        raise Error, I18n.t('import_list.errors.too_many_columns', count: MAX_COLUMNS)
      end

      raise Error, I18n.t('import_list.errors.no_data_rows') if rows.blank?

      if rows.size > MAX_ROWS
        raise Error, I18n.t('import_list.errors.too_many_rows', count: MAX_ROWS)
      end

      [headers, *rows.map { |row| headers.each_index.map { |index| row[index].to_s } }]
    rescue CSV::MalformedCSVError => e
      raise Error, I18n.t('import_list.errors.invalid_csv', message: e.message)
    end

    def validate_file!(file)
      raise Error, I18n.t('import_list.errors.file_required') if file.blank?

      unless file.respond_to?(:read)
        raise Error, I18n.t('import_list.errors.file_required')
      end

      filename = file.try(:original_filename).presence || file.try(:path)

      unless filename.to_s.downcase.end_with?('.csv')
        raise Error, I18n.t('import_list.errors.invalid_file_type')
      end

      return if file.size.to_i <= MAX_FILE_SIZE

      raise Error, I18n.t('import_list.errors.file_too_large', size: MAX_FILE_SIZE / 1.megabyte)
    end

    def normalize_encoding(content)
      content = content.dup.force_encoding(Encoding::UTF_8)

      unless content.valid_encoding?
        content = content.encode(Encoding::UTF_8, invalid: :replace, undef: :replace, replace: '')
      end

      content.delete_prefix("\uFEFF")
    end

    def normalize_headers(row)
      used = {}

      row.map.with_index do |value, index|
        base = value.to_s.strip
        base = I18n.t('import_list.column_number', number: index + 1) if base.blank?

        candidate = base
        suffix = 2

        while used.key?(candidate.downcase)
          candidate = "#{base} (#{suffix})"
          suffix += 1
        end

        used[candidate.downcase] = true
        candidate
      end
    end
  end
end
