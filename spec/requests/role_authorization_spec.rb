# frozen_string_literal: true

RSpec.describe 'Role authorization' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:, role: User::ADMIN_ROLE) }
  let(:editor) { create(:user, account:, role: User::EDITOR_ROLE) }
  let(:viewer) { create(:user, account:, role: User::VIEWER_ROLE) }
  let(:folder) { create(:template_folder, account:, author: admin) }
  let(:template) { create(:template, account:, author: admin, folder:, attachment_count: 0) }
  let(:api_template) { create(:template, account:, author: admin, folder:, attachment_count: 1) }
  let(:submission) { create(:submission, :with_submitters, template: api_template, created_by_user: admin) }

  def api_headers(user)
    { 'x-auth-token' => user.access_token.token }
  end

  describe 'web navigation and settings' do
    it 'allows admins to access user and account administration' do
      sign_in(admin)

      get settings_users_path
      expect(response).to have_http_status(:ok)

      get settings_account_path
      expect(response).to have_http_status(:ok)

      get settings_api_index_path
      expect(response).to have_http_status(:ok)

      get settings_mcp_index_path
      expect(response).to have_http_status(:ok)
    end

    it 'denies editors access to user and account administration' do
      sign_in(editor)

      [settings_users_path, settings_account_path, settings_api_index_path, settings_mcp_index_path].each do |path|
        get path
        expect(response).to have_http_status(:redirect)
      end
    end

    it 'denies viewers access to user and account administration' do
      sign_in(viewer)

      [settings_users_path, settings_account_path, settings_api_index_path, settings_mcp_index_path].each do |path|
        get path
        expect(response).to have_http_status(:redirect)
      end
    end

    it 'allows all roles to access profile and MFA' do
      [admin, editor, viewer].each do |user|
        sign_in(user)

        get settings_profile_index_path
        expect(response).to have_http_status(:ok)

        get mfa_setup_path
        expect(response).to have_http_status(:ok)
      end
    end

    it 'allows editors to use account-wide template custom fields but not viewers' do
      sign_in(editor)

      post account_custom_fields_path, params: {
        value: [{ uuid: SecureRandom.uuid, name: 'Custom field', type: 'text' }]
      }

      expect(response).to have_http_status(:ok)

      sign_in(viewer)

      post account_custom_fields_path, params: {
        value: [{ uuid: SecureRandom.uuid, name: 'Custom field', type: 'text' }]
      }

      expect(response).to have_http_status(:redirect)
    end
  end

  describe 'web template and submission authorization' do
    it 'allows viewers to view templates and submissions' do
      sign_in(viewer)

      get template_path(template)
      expect(response).to have_http_status(:ok)

      get submission_path(submission)
      expect(response).to have_http_status(:ok)
    end

    it 'allows editors to create and archive templates' do
      sign_in(editor)

      expect do
        post templates_path, params: { template: { name: 'Editor template' } }
      end.to change(Template, :count).by(1)

      expect do
        delete template_path(template)
      end.to change { template.reload.archived_at }.from(nil)
    end

    it 'denies viewers template mutations' do
      sign_in(viewer)

      expect do
        post templates_path, params: { template: { name: 'Viewer template' } }
      end.not_to change(Template, :count)

      delete template_path(template)

      expect(response).to have_http_status(:redirect)
      expect(template.reload.archived_at).to be_nil
    end

    it 'allows editors to sign themselves but not viewers' do
      sign_in(editor)

      expect do
        put "/start_form_self/#{template.id}"
      end.to change(Submission, :count).by(1)

      sign_in(viewer)

      expect do
        put "/start_form_self/#{template.id}"
      end.not_to change(Submission, :count)

      expect(response).to have_http_status(:redirect)
    end

    it 'does not allow editors to archive existing signature requests' do
      sign_in(editor)

      delete submission_path(submission)

      expect(response).to have_http_status(:redirect)
      expect(submission.reload.archived_at).to be_nil
    end
  end

  describe 'API authorization' do
    it 'allows all roles to read their API identity, templates and submissions' do
      [admin, editor, viewer].each do |user|
        get '/api/user', headers: api_headers(user)
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body['email']).to eq(user.email)

        get '/api/templates', headers: api_headers(user)
        expect(response).to have_http_status(:ok)

        get '/api/submissions', headers: api_headers(user)
        expect(response).to have_http_status(:ok)
      end
    end

    it 'allows editors to update and archive templates' do
      put "/api/templates/#{template.id}", headers: api_headers(editor), params: { name: 'Updated' }.to_json
      expect(response).to have_http_status(:ok)
      expect(template.reload.name).to eq('Updated')

      delete "/api/templates/#{template.id}", headers: api_headers(editor)
      expect(response).to have_http_status(:ok)
      expect(template.reload.archived_at).to be_present
    end

    it 'denies viewers template mutations' do
      put "/api/templates/#{template.id}", headers: api_headers(viewer), params: { name: 'Updated' }.to_json
      expect(response).to have_http_status(:forbidden)

      delete "/api/templates/#{template.id}", headers: api_headers(viewer)
      expect(response).to have_http_status(:forbidden)
      expect(template.reload.archived_at).to be_nil
    end

    it 'allows admins and editors to create signature requests' do
      [admin, editor].each do |user|
        expect do
          post '/api/submissions', headers: api_headers(user), params: {
            template_id: api_template.id,
            send_email: false,
            submitters: [{ role: api_template.submitters.first['name'], email: 'signer@example.com' }]
          }.to_json
        end.to change(Submission, :count).by(1)

        expect(response).to have_http_status(:ok)
      end
    end

    it 'denies viewers from creating signature requests' do
      expect do
        post '/api/submissions', headers: api_headers(viewer), params: {
          template_id: api_template.id,
          send_email: false,
          submitters: [{ role: api_template.submitters.first['name'], email: 'signer@example.com' }]
        }.to_json
      end.not_to change(Submission, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it 'does not allow editors or viewers to update or archive existing requests' do
      [editor, viewer].each do |user|
        put "/api/submissions/#{submission.id}", headers: api_headers(user), params: { name: 'Changed' }.to_json
        expect(response).to have_http_status(:forbidden)

        delete "/api/submissions/#{submission.id}", headers: api_headers(user)
        expect(response).to have_http_status(:forbidden)
      end

      expect(submission.reload.archived_at).to be_nil
    end

    it 'does not allow editors to update submitters' do
      put "/api/submitters/#{submission.submitters.first.id}",
          headers: api_headers(editor), params: { name: 'Changed' }.to_json

      expect(response).to have_http_status(:forbidden)
    end

    it 'denies cross-account access' do
      other_user = create(:user, account: create(:account), role: User::ADMIN_ROLE)

      get "/api/templates/#{template.id}", headers: api_headers(other_user)

      expect(response).to have_http_status(:forbidden)
    end
  end
end
