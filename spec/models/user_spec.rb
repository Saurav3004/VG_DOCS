# frozen_string_literal: true

RSpec.describe User do
  describe 'roles' do
    it 'exposes only Admin, Editor and Viewer as assignable roles' do
      expect(User::ROLES).to eq(%w[admin editor viewer])
      expect(User::ASSIGNABLE_ROLES).to eq(%w[admin editor viewer])
      expect(User::ROLES).not_to include('integration')
    end

    it 'defaults new users to admin for setup and internal creation paths' do
      expect(described_class.new.role).to eq(User::ADMIN_ROLE)
    end

    it 'accepts the three supported roles' do
      User::ROLES.each do |role|
        expect(build(:user, role:)).to be_valid
      end
    end

    it 'accepts the preserved integration value without exposing it as assignable' do
      user = build(:user, role: 'integration')

      expect(user).to be_valid
      expect(User::ASSIGNABLE_ROLES).not_to include(user.role)
    end

    it 'rejects an unsupported role when the role changes' do
      user = build(:user)
      user.role = 'superuser'

      expect(user).not_to be_valid
      expect(user.errors[:role]).to be_present
    end

    it 'provides role predicates' do
      expect(build(:user, role: 'admin')).to be_admin
      expect(build(:user, role: 'editor')).to be_editor
      expect(build(:user, role: 'viewer')).to be_viewer
    end
  end
end
