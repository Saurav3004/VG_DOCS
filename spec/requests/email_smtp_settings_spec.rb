# frozen_string_literal: true

RSpec.describe 'Email SMTP settings' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:) }
  let(:editor) { create(:user, :editor, account:) }
  let(:viewer) { create(:user, :viewer, account:) }
  let(:other_account) { create(:account) }
  let!(:smtp_config) do
    create(:encrypted_config, account:, key: EncryptedConfig::EMAIL_SMTP_KEY, value: {
             host: 'smtp.gmail.com',
             port: '465',
             username: 'user@gmail.com',
             password: 'password',
             from_email: 'user@gmail.com'
           })
  end
  let!(:storage_config) do
    create(:encrypted_config, account:, key: EncryptedConfig::FILES_STORAGE_KEY, value: { service: 'disk' })
  end
  let!(:other_account_smtp_config) do
    create(:encrypted_config, account: other_account, key: EncryptedConfig::EMAIL_SMTP_KEY, value: {
             host: 'smtp.other.example.com',
             port: '587',
             from_email: 'other@example.com'
           })
  end

  describe 'DELETE /settings/email/:id' do
    it 'allows an admin to remove only the current account SMTP configuration' do
      sign_in(admin)

      expect do
        delete settings_email_path(smtp_config)
      end.to change(EncryptedConfig, :count).by(-1)

      expect(response).to redirect_to(settings_email_index_path)
      expect(EncryptedConfig.exists?(smtp_config.id)).to be(false)
      expect(EncryptedConfig.exists?(storage_config.id)).to be(true)
      expect(EncryptedConfig.exists?(other_account_smtp_config.id)).to be(true)
    end

    it 'denies non-admin users' do
      [editor, viewer].each do |user|
        sign_in(user)

        expect do
          delete settings_email_path(smtp_config)
        end.not_to change(EncryptedConfig, :count)

        expect(response).to redirect_to(root_path)
        expect(EncryptedConfig.exists?(smtp_config.id)).to be(true)
      end
    end
  end
end
