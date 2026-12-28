# frozen_string_literal: true

RSpec.describe 'Users role management' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:, role: User::ADMIN_ROLE) }
  let(:editor) { create(:user, account:, role: User::EDITOR_ROLE) }
  let(:viewer) { create(:user, account:, role: User::VIEWER_ROLE) }

  before { sign_in(admin) }

  describe 'POST /users' do
    let(:valid_params) do
      {
        first_name: 'New',
        last_name: 'User',
        email: 'new.user@example.com',
        password: 'password',
        role: 'editor'
      }
    end

    it 'creates a user with the selected role' do
      expect do
        post users_path, params: { user: valid_params }
      end.to change(User, :count).by(1)

      expect(response).to have_http_status(:redirect)
      expect(User.find_by(email: valid_params[:email]).role).to eq('editor')
    end

    it 'does not create a user when the role is missing' do
      expect do
        post users_path, params: { user: valid_params.except(:role) }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it 'does not create a user with an unsupported role' do
      expect do
        post users_path, params: { user: valid_params.merge(role: 'integration') }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it 'does not allow an editor to create users' do
      sign_in(editor)

      expect do
        post users_path, params: { user: valid_params }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:redirect)
    end

    it 'does not allow a viewer to create users' do
      sign_in(viewer)

      expect do
        post users_path, params: { user: valid_params }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:redirect)
    end
  end

  describe 'PATCH /users/:id' do
    it 'updates another user role' do
      patch user_path(editor), params: { user: { role: 'viewer' } }

      expect(response).to have_http_status(:redirect)
      expect(editor.reload.role).to eq('viewer')
    end

    it 'rejects an unsupported role without changing the stored role' do
      patch user_path(editor), params: { user: { role: 'integration' } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(editor.reload.role).to eq('editor')
    end

    it 'does not allow the current admin to change their own role' do
      patch user_path(admin), params: { user: { role: 'viewer' } }

      expect(response).to have_http_status(:redirect)
      expect(admin.reload.role).to eq('admin')
    end

    it 'does not allow managing a user from another account' do
      other_user = create(:user, account: create(:account), role: 'viewer')

      patch user_path(other_user), params: { user: { role: 'admin' } }

      expect(response).to have_http_status(:redirect)
      expect(other_user.reload.role).to eq('viewer')
    end

    it 'does not allow an editor to update users' do
      sign_in(editor)

      patch user_path(viewer), params: { user: { role: 'admin' } }

      expect(response).to have_http_status(:redirect)
      expect(viewer.reload.role).to eq('viewer')
    end
  end

  describe 'invitation activation' do
    it 'preserves the selected role when the invited user sets a password' do
      post users_path, params: {
        user: {
          first_name: 'Invited',
          last_name: 'Viewer',
          email: 'invited.viewer@example.com',
          role: 'viewer'
        }
      }

      invited_user = User.find_by(email: 'invited.viewer@example.com')
      token = UserMailer.invitation_email(invited_user).instance_variable_get(:@token)

      put invitation_path, params: {
        user: {
          reset_password_token: token,
          password: 'newpassword',
          password_confirmation: 'newpassword'
        }
      }

      expect(invited_user.reload.role).to eq('viewer')
      expect(invited_user.encrypted_password).to be_present
    end
  end
end
