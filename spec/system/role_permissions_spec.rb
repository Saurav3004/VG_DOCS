# frozen_string_literal: true

RSpec.describe 'Role-based UI visibility' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account:, role: User::ADMIN_ROLE) }
  let(:editor) { create(:user, account:, role: User::EDITOR_ROLE) }
  let(:viewer) { create(:user, account:, role: User::VIEWER_ROLE) }
  let(:template) { create(:template, account:, author: admin, attachment_count: 0) }
  let(:submission) { create(:submission, :with_submitters, template:, created_by_user: admin) }

  it 'shows role options with Viewer as the default for admin-created users' do
    sign_in(admin)
    visit settings_users_path

    click_link 'New User'

    within '#modal' do
      expect(page).to have_select('Role', options: %w[Admin Editor Viewer], selected: 'Viewer')
    end
  end

  it 'shows editor template actions while hiding user and account administration' do
    sign_in(editor)
    visit template_path(template)

    expect(page).to have_link(href: edit_template_path(template))
    expect(page).to have_css('#send_to_recipients_button')
    expect(page).to have_text(/Sign it yourself/i)
    expect(page).to have_no_link(href: settings_users_path)
    expect(page).to have_no_link(href: settings_account_path)
  end

  it 'keeps viewer document access read-only' do
    sign_in(viewer)
    visit template_path(template)

    expect(page).to have_no_link(href: edit_template_path(template))
    expect(page).to have_no_css('#send_to_recipients_button')
    expect(page).to have_no_text(/Sign it yourself/i)

    visit submission_path(submission)

    expect(page).to have_current_path(submission_path(submission))
    expect(page).to have_no_link(href: settings_users_path)
    expect(page).to have_no_link(href: settings_account_path)
  end

  it 'allows all roles to access profile and MFA pages' do
    [admin, editor, viewer].each do |user|
      sign_in(user)

      visit settings_profile_index_path
      expect(page).to have_field('user[email]', with: user.email)

      visit mfa_setup_path
      expect(page).to have_current_path(mfa_setup_path)
    end
  end

  it 'denies editors and viewers direct access to account settings' do
    [editor, viewer].each do |user|
      sign_in(user)
      visit settings_account_path

      expect(page).to have_current_path(root_path)
    end
  end
end
