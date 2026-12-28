# frozen_string_literal: true

RSpec.describe Ability do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:, role: User::ADMIN_ROLE) }
  let(:editor) { create(:user, account:, role: User::EDITOR_ROLE) }
  let(:viewer) { create(:user, account:, role: User::VIEWER_ROLE) }
  let(:integration) { create(:user, account:, role: 'integration') }
  let(:template) { Template.new(account:, author: admin) }
  let(:submission) { Submission.new(account:, template:, created_by_user: admin) }

  describe 'admin permissions' do
    subject(:ability) { described_class.new(admin) }

    it 'can manage users, account settings and API/MCP tokens' do
      expect(ability.can?(:manage, User)).to be(true)
      expect(ability.can?(:manage, account)).to be(true)
      expect(ability.can?(:manage, AccountConfig.new(account:))).to be(true)
      expect(ability.can?(:manage, EncryptedConfig.new(account:))).to be(true)
      expect(ability.can?(:manage, AccessToken.new(user: admin))).to be(true)
      expect(ability.can?(:manage, McpToken.new(user: admin))).to be(true)
      expect(ability.can?(:manage, :mcp)).to be(true)
    end

    it 'can manage templates and existing signature requests' do
      expect(ability.can?(:read, template)).to be(true)
      expect(ability.can?(:create, Template)).to be(true)
      expect(ability.can?(:update, template)).to be(true)
      expect(ability.can?(:destroy, template)).to be(true)
      expect(ability.can?(:manage, submission)).to be(true)
      expect(ability.can?(:manage, :resend_all)).to be(true)
    end
  end

  describe 'editor permissions' do
    subject(:ability) { described_class.new(editor) }

    it 'can manage templates and create/send new signature requests' do
      expect(ability.can?(:create, Template)).to be(true)
      expect(ability.can?(:update, template)).to be(true)
      expect(ability.can?(:destroy, template)).to be(true)
      expect(ability.can?(:read, Submission.new(account:))).to be(true)
      expect(ability.can?(:create, Submission)).to be(true)
      expect(ability.can?(:create, Submission.new(account:))).to be(true)
    end

    it 'cannot manage users, account settings or API/MCP tokens' do
      expect(ability.can?(:manage, User)).to be(false)
      expect(ability.can?(:manage, account)).to be(false)
      expect(ability.can?(:manage, AccountConfig.new(account:))).to be(false)
      expect(ability.can?(:manage, EncryptedConfig.new(account:))).to be(false)
      expect(ability.can?(:manage, AccessToken.new(user: editor))).to be(false)
      expect(ability.can?(:manage, McpToken.new(user: editor))).to be(false)
      expect(ability.can?(:manage, :mcp)).to be(false)
    end

    it 'cannot edit, resend, archive or delete existing signature requests' do
      expect(ability.can?(:update, submission)).to be(false)
      expect(ability.can?(:destroy, submission)).to be(false)
      expect(ability.can?(:manage, :resend_all)).to be(false)
      expect(ability.can?(:update, Submitter.new(account:))).to be(false)
    end

    it 'can use role-authorized MCP tools and account-wide template custom fields' do
      expect(ability.can?(:use, :mcp)).to be(true)
      expect(ability.can?(:create, Template.new(account:, author: editor))).to be(true)
    end
  end

  describe 'viewer permissions' do
    subject(:ability) { described_class.new(viewer) }

    it 'can read documents and templates' do
      expect(ability.can?(:read, template)).to be(true)
      expect(ability.can?(:read, submission)).to be(true)
      expect(ability.can?(:read, Submitter.new(account:))).to be(true)
    end

    it 'cannot mutate templates or signature requests' do
      expect(ability.can?(:create, Template)).to be(false)
      expect(ability.can?(:update, template)).to be(false)
      expect(ability.can?(:destroy, template)).to be(false)
      expect(ability.can?(:create, Submission)).to be(false)
      expect(ability.can?(:update, submission)).to be(false)
      expect(ability.can?(:destroy, submission)).to be(false)
    end

    it 'cannot manage users, account settings or tokens' do
      expect(ability.can?(:manage, User)).to be(false)
      expect(ability.can?(:manage, account)).to be(false)
      expect(ability.can?(:manage, AccessToken.new(user: viewer))).to be(false)
      expect(ability.can?(:manage, McpToken.new(user: viewer))).to be(false)
      expect(ability.can?(:manage, :mcp)).to be(false)
    end

    it 'can use read-only MCP tools and self-service profile' do
      expect(ability.can?(:use, :mcp)).to be(true)
      expect(ability.can?(:manage, :profile)).to be(true)
    end
  end

  describe 'unsupported roles' do
    it 'denies integration users by default' do
      ability = described_class.new(integration)

      expect(ability.can?(:read, template)).to be(false)
      expect(ability.can?(:manage, :profile)).to be(false)
      expect(ability.can?(:use, :mcp)).to be(false)
    end

    it 'denies unknown roles by default' do
      user = build(:user, account:, role: 'superuser')
      ability = described_class.new(user)

      expect(ability.can?(:read, template)).to be(false)
      expect(ability.can?(:manage, :profile)).to be(false)
      expect(ability.can?(:use, :mcp)).to be(false)
    end
  end

  describe 'MCP tool visibility' do
    it 'lists write tools only for roles that can execute them' do
      admin_tools = McpController.tools_for(described_class.new(admin)).pluck(:name)
      editor_tools = McpController.tools_for(described_class.new(editor)).pluck(:name)
      viewer_tools = McpController.tools_for(described_class.new(viewer)).pluck(:name)

      expect(admin_tools).to include('create_template', 'send_documents', 'search_documents')
      expect(editor_tools).to include('create_template', 'send_documents', 'search_documents')
      expect(viewer_tools).to include('search_templates', 'load_template', 'search_documents')
      expect(viewer_tools).not_to include('create_template', 'send_documents')
    end
  end
end
