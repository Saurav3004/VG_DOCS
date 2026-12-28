# frozen_string_literal: true

RSpec.describe 'MCP role authorization' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:, role: User::ADMIN_ROLE) }
  let(:editor) { create(:user, account:, role: User::EDITOR_ROLE) }
  let(:viewer) { create(:user, account:, role: User::VIEWER_ROLE) }
  let(:folder) { create(:template_folder, account:, author: admin) }
  let(:template) { create(:template, account:, author: admin, folder:, attachment_count: 1) }

  before do
    AccountConfig.create!(account:, key: AccountConfig::ENABLE_MCP_KEY, value: true)
  end

  def token_for(user)
    user.mcp_tokens.create!(name: 'Test token').token
  end

  def rpc_with_token(token, method, params = {})
    post '/mcp', params: {
      jsonrpc: '2.0',
      id: 1,
      method:,
      params:
    }.to_json, headers: {
      'Content-Type' => 'application/json',
      'Authorization' => "Bearer #{token}"
    }
  end

  def tool_names(user)
    rpc_with_token(token_for(user), 'tools/list')

    response.parsed_body.dig('result', 'tools').pluck('name')
  end

  describe 'tools/list' do
    it 'shows all tools to admins and editors' do
      expect(tool_names(admin)).to include('search_templates', 'load_template', 'search_documents',
                                           'create_template', 'send_documents')
      expect(tool_names(editor)).to include('search_templates', 'load_template', 'search_documents',
                                            'create_template', 'send_documents')
    end

    it 'shows only read-only tools to viewers' do
      expect(tool_names(viewer)).to contain_exactly('search_templates', 'load_template', 'search_documents')
    end
  end

  describe 'tool execution' do
    it 'allows admins and editors to create templates' do
      [admin, editor].each do |user|
        expect do
          rpc_with_token(token_for(user), 'tools/call', {
                           name: 'create_template',
                           arguments: { name: "#{user.role} template" }
                         })
        end.to change(Template, :count).by(1)

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body['error']).to be_nil
      end
    end

    it 'denies viewers template creation without creating a default folder' do
      isolated_account = create(:account)
      isolated_viewer = create(:user, account: isolated_account, role: User::VIEWER_ROLE)
      AccountConfig.create!(account: isolated_account, key: AccountConfig::ENABLE_MCP_KEY, value: true)

      expect do
        rpc_with_token(token_for(isolated_viewer), 'tools/call', {
                         name: 'create_template',
                         arguments: { name: 'Viewer template' }
                       })
      end.not_to change(Template, :count)

      expect(response).to have_http_status(:forbidden)
      expect(isolated_account.template_folders.count).to eq(0)
    end

    it 'allows admins and editors to send signature requests' do
      [admin, editor].each do |user|
        expect do
          rpc_with_token(token_for(user), 'tools/call', {
                           name: 'send_documents',
                           arguments: {
                             template_id: template.id,
                             submitters: [{ role: template.submitters.first['name'], email: 'signer@example.com' }]
                           }
                         })
        end.to change(Submission, :count).by(1)

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body['error']).to be_nil
      end
    end

    it 'denies viewers from sending signature requests' do
      expect do
        rpc_with_token(token_for(viewer), 'tools/call', {
                         name: 'send_documents',
                         arguments: {
                           template_id: template.id,
                           submitters: [{ role: template.submitters.first['name'], email: 'signer@example.com' }]
                         }
                       })
      end.not_to change(Submission, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it 'applies role changes to subsequent requests with the same token' do
      token = token_for(editor)

      rpc_with_token(token, 'tools/call', {
                       name: 'create_template',
                       arguments: { name: 'Before role change' }
                     })

      expect(response).to have_http_status(:ok)

      editor.update!(role: User::VIEWER_ROLE)

      expect do
        rpc_with_token(token, 'tools/call', {
                         name: 'create_template',
                         arguments: { name: 'After role change' }
                       })
      end.not_to change(Template, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it 'rejects archived tokens' do
      mcp_token = editor.mcp_tokens.create!(name: 'Archived token')
      token = mcp_token.token
      mcp_token.update!(archived_at: Time.current)

      rpc_with_token(token, 'tools/list')

      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects tokens belonging to archived accounts' do
      token = token_for(editor)
      account.update!(archived_at: Time.current)

      rpc_with_token(token, 'tools/list')

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'token management' do
    it 'allows only admins to access MCP settings' do
      sign_in(admin)
      get settings_mcp_index_path
      expect(response).to have_http_status(:ok)

      sign_in(editor)
      get settings_mcp_index_path
      expect(response).to have_http_status(:redirect)

      sign_in(viewer)
      get settings_mcp_index_path
      expect(response).to have_http_status(:redirect)
    end

    it 'creates an admin token for the current admin even if user_id is forged' do
      sign_in(admin)

      expect do
        post settings_mcp_index_path, params: { mcp_token: { name: 'Admin token', user_id: editor.id } }
      end.to change(McpToken, :count).by(1)

      expect(McpToken.last.user_id).to eq(admin.id)
    end

    it 'does not allow editors or viewers to create MCP tokens' do
      [editor, viewer].each do |user|
        sign_in(user)

        expect do
          post settings_mcp_index_path, params: { mcp_token: { name: 'Forged token' } }
        end.not_to change(McpToken, :count)

        expect(response).to have_http_status(:redirect)
      end
    end
  end
end
