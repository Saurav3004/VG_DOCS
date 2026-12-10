# Venture Global presentation redesign

Initial implementation and verification report, 9 December 2026, with branding consistency corrections on 10 December 2026. The [initial audit](vg-ui-audit.md) records the architecture, original gaps and full screen inventory. The [correction results](#branding-consistency-corrections--10-december-2026) below describe the current changes and limitations; earlier verification evidence remains historical.

## Delivery status

The shared VG presentation system now covers all three Rails layouts, management content, authentication, standalone/Turbo dialogs, editor control regions and signer control regions. This is a UI-only working-tree change. Full acceptance remains pending authenticated browser verification; no test-account credentials were provided during this run.

| Screens | Implementation status | Browser status |
| --- | --- | --- |
| Dashboard | Distinct overview at `/` and `/dashboard`: labeled dataset switcher, current-page KPI cards, submission-status distribution or folders, compact record table, search/filter controls and pagination | Read-only rendered-request checks passed; live password login remains unverified |
| Templates list, archived, shared, folders, detail, archived submissions | VG cards, headings, actions, status, filters and pagination | Account login required |
| Template creation/upload/clone/preferences/share/QR/embedding/export/move dialogs | VG shared fragments and standalone controls; QR retains original print geometry | Account login required |
| Template editor, field/role/properties panels, revisions, document tools, menus, mobile drawer | VG toolbar, mark, scoped panels/dialogs/menus; all Vue scripts unchanged | Account login required |
| Submissions list, archived, detail, recipients, search, events | Dedicated management list with VG row cards, filters and full actions; dashboard KPI cards are confined to the overview | Read-only rendered-request checks passed for the list; live password login remains unverified |
| Submission create/send/edit/filter/export dialogs | Shared VG forms, modal and drawer presentation | Account login required |
| Settings overview, profile/account, users/archived/integration, API/testing API, email, storage, notifications, e-signature, SMS, SSO, personalization, webhooks/events/secrets/HMAC, MCP | Shared VG navigation, sections, form controls, tables and dialogs | Account login required |
| Login and password recovery | VG panel, Inter, controls, branding, discreet attribution | Desktop/mobile captured and inspected |
| OTP, reset, setup, invitation acceptance, MFA | VG authentication/shared dialog controls; fields and submissions preserved | Source checked; flow requires account/token |
| Active signer page | VG brand, header, action controls, step/signature panel, surrounding background | Existing unfinished signer captured on desktop/mobile; no signature submitted |
| Completion page | VG brand, completed heading, surface/card, original document name/date and attribution | Existing completed signer captured on desktop/mobile |
| Public start/private/email verification/error/completion | VG panel, branding and controls | Existing selected start link returns 404; a public link was not enabled for testing |
| Expired/archived/declined/delegated/awaiting/email 2FA/success/mobile draw | Shared VG public panels and controls | Source checked; corresponding real states not exercised |
| Landing and static error pages | VG presentation and local Inter; error pages independent of Rails/Webpack availability | Desktop/mobile captured and inspected |
| Signature/initial edit, access-token reveal, PDF verification, newsletter | VG shared controls/dialogs and statuses | Source checked |

## Shared presentation components

- All 37 exact supplied colors remain CSS variables in `vg-tokens.scss`; semantic actions, borders, status, elevated surfaces and six data-series tokens share that palette.
- Inter 300/400/500/700 is self-hosted. General application type stays separate from the exact analytics pt scale.
- Existing Tailwind role/status class names map to VG data colors. Role order, UUIDs and all scripts remain unchanged. DaisyUI has one VG theme; the original beige/purple theme was removed from active theming.
- Buttons, inputs/textareas/selects, checks/radios/toggles, tables and stacked mobile rows, cards, menus/dropdowns, tabs, badges, alerts, loading/focus/disabled states, modals/drawers, tooltips, pagination and empty states share VG presentation.
- `vg-shell.scss` owns management/authentication; `vg-workspaces.scss` owns page structures, settings sections, analytics cards and isolated editor/signer controls. Document page and signature canvas selectors are excluded.

## Preserved functionality and original content

No controllers, routes, API contracts, models, migrations, permissions or backend business logic changed. Editor Vue script blocks remain byte-identical to HEAD. The completion component only drops unused promotional icon imports and registrations; localized availability values and the bulk-email notice are presentation changes. Protected document/area/page/selection/drag/signature-validation/calculator components were explicitly checked unchanged. Existing form URLs/methods, hidden fields, Turbo frames/custom elements, modal actions, recipient IDs, inline field geometry and document rendering remain intact.

Original DocuSeal licensing attribution, product identifiers and email attribution remain. Customer navigation and promotional links were subsequently corrected on 10 December 2026 as recorded below. Document content, captured signatures, customer assets, authentic flag illustrations and native OS navigation are retained. Paid-feature restrictions remain; their customer-facing sales presentation now uses neutral availability messages. No fake features or records were added.

The supplied repository SVGs are explicitly temporary typographic placeholders. They are reused throughout the interface and are **not** represented as official VG artwork. The favicon/PWA bitmap derives from that same placeholder. No separate approved design PDF or logo artwork was available.

## Analytics limitation

The existing controllers expose paginated records, not account-wide aggregates or historical chart series. KPI cards summarize only loaded records and are explicitly labeled “Current page.” No account totals, trend series or fabricated activity were added. There are no unsupported charts.

## Verification results

- Exact palette: **37/37**, no missing or substituted values.
- Four Inter WOFF2 files: valid headers/lengths; actual browser text uses Inter.
- Compiled analytics typography: **12/12 stylesheet-cascade checks passed**, covering all specified pt sizes/weights and confirming ordinary application inputs remain 16px. Empty verification elements were used; this was not an authenticated dashboard screenshot.
- AA normal-text contrast: primary/white **12.86:1**, secondary/white **6.82:1**, error/white **7.76:1**, information/white **5.08:1**. Interactive border/white **3.75:1**. Red/white is **4.06:1**, so red is reserved for brand emphasis and non-text accents.
- Current Rails-aware ERB compilation: **425 unique repository files, no syntax errors** (including the four new dashboard partials and icon/fragment views).
- Changed Vue templates: **34 compiled successfully**. Changed JavaScript and Tailwind configuration passed `node --check`.
- Both SCSS bundles compiled. Production Shakapacker/Webpack compiled successfully with **16 warnings** (Sass import deprecations and bundle size); a Tailwind content warning concerns the existing dynamic stylesheet configuration.
- The locked Yarn download remained unavailable. Build dependencies were installed with npm in `tmp/build-deps`; an AJV peer-resolution problem was corrected there. Repository `package.json` and `yarn.lock` did not change. A reproducible Yarn installation remains unverified.
- Presentation-path `git diff --check`: passed. Whole-workspace check reports one **pre-existing** trailing-whitespace issue in `.dockerignore:35`; that out-of-scope file was preserved.
- ESLint reports two pre-existing camelcase errors in the unchanged `selection_context_menu.vue` script (`font_type`, `font_size`). They were not fixed because editor logic is outside scope.

## Browser evidence and remaining checks

Headless Chrome inspected the actual running local app at **1440×1000** and **390×844**. Screenshots are in `tmp/vg-screenshots`; structured results are in `results.json` and `interactions.json`. Login, recovery, landing, active signing, completion and 404 screens have no horizontal page overflow or JavaScript page errors. All four Inter weights loaded successfully. Native email-format validation, opening the signer step panel, opening the decline dialog and closing it with Escape passed. The inactive selected start link returned the real VG 404 screen. Protected templates/submissions/settings paths still redirect to login.

The first screenshot review found and corrected a signer control foreground issue and a short completion-page background. Final mobile completion panels have consistent side margins. The document itself was retained. Signed-in dashboard/templates/editor/submissions/settings screenshots, login/logout success, upload/create/edit/submission flows, filters/pagination, settings saves and editor drag interactions remain unverified without an existing test-account login. No real signature, settings save, upload, email or destructive action was submitted for testing.

The local Docker runtime was started and the existing app container restarted after PostgreSQL became healthy. Only presentation views, compiled frontend assets and branding were copied into that existing container for verification. Docker, SMTP, Azure and deployment configuration files were not edited.

## Files

The Dashboard/Submissions follow-up separates their presentation without changing the root controller's existing dispatch, saved selection, routes or permissions. Seven read-only request checks use existing users in an in-memory Warden test context; they cover both overview selections, dedicated lists, `/dashboard`, filtering and empty results. No accounts or document records were created. The current test database has no active submissions, so populated submission-table behavior has source coverage but could not be visually checked with an active record. Template overview rendering was also checked with an existing template. Comparison screenshots are in `tmp/vg-dashboard-check` and explicitly use rendered test responses rather than a successful browser password login. Desktop and mobile comparisons have no horizontal page overflow; navigation enhancement initializes, and the selected dataset uses white text on VG Blue.

Additional dashboard presentation files:

- [app/views/dashboard/_vg_overview.html.erb](../app/views/dashboard/_vg_overview.html.erb)
- [app/views/dashboard/_vg_switcher.html.erb](../app/views/dashboard/_vg_switcher.html.erb)
- [app/views/dashboard/_vg_submissions_overview.html.erb](../app/views/dashboard/_vg_submissions_overview.html.erb)
- [app/views/dashboard/_vg_templates_overview.html.erb](../app/views/dashboard/_vg_templates_overview.html.erb)

The file index below includes pre-existing Phase 1/2 presentation files carried forward and expanded in this delivery. Unrelated pre-existing Docker/local-data changes are excluded.

### Modified tracked presentation files (148)

**app/javascript**

- [app/javascript/application.js](../app/javascript/application.js)
- [app/javascript/application.scss](../app/javascript/application.scss)
- [app/javascript/form.scss](../app/javascript/form.scss)

**app/javascript/submission_form**

- [app/javascript/submission_form/completed.vue](../app/javascript/submission_form/completed.vue)
- [app/javascript/submission_form/form.vue](../app/javascript/submission_form/form.vue)
- [app/javascript/submission_form/search.vue](../app/javascript/submission_form/search.vue)
- [app/javascript/submission_form/signature_step.vue](../app/javascript/submission_form/signature_step.vue)

**app/javascript/template_builder**

- [app/javascript/template_builder/area_title.vue](../app/javascript/template_builder/area_title.vue)
- [app/javascript/template_builder/builder.vue](../app/javascript/template_builder/builder.vue)
- [app/javascript/template_builder/conditions_modal.vue](../app/javascript/template_builder/conditions_modal.vue)
- [app/javascript/template_builder/custom_field.vue](../app/javascript/template_builder/custom_field.vue)
- [app/javascript/template_builder/description_modal.vue](../app/javascript/template_builder/description_modal.vue)
- [app/javascript/template_builder/documents_editor_modal.vue](../app/javascript/template_builder/documents_editor_modal.vue)
- [app/javascript/template_builder/dynamic_block_menu.vue](../app/javascript/template_builder/dynamic_block_menu.vue)
- [app/javascript/template_builder/dynamic_menu.vue](../app/javascript/template_builder/dynamic_menu.vue)
- [app/javascript/template_builder/field.vue](../app/javascript/template_builder/field.vue)
- [app/javascript/template_builder/field_context_menu.vue](../app/javascript/template_builder/field_context_menu.vue)
- [app/javascript/template_builder/field_context_modal.vue](../app/javascript/template_builder/field_context_modal.vue)
- [app/javascript/template_builder/field_context_submenu.vue](../app/javascript/template_builder/field_context_submenu.vue)
- [app/javascript/template_builder/field_settings.vue](../app/javascript/template_builder/field_settings.vue)
- [app/javascript/template_builder/field_submitter.vue](../app/javascript/template_builder/field_submitter.vue)
- [app/javascript/template_builder/field_type.vue](../app/javascript/template_builder/field_type.vue)
- [app/javascript/template_builder/font_modal.vue](../app/javascript/template_builder/font_modal.vue)
- [app/javascript/template_builder/formula_modal.vue](../app/javascript/template_builder/formula_modal.vue)
- [app/javascript/template_builder/google_drive_document_settings.vue](../app/javascript/template_builder/google_drive_document_settings.vue)
- [app/javascript/template_builder/google_drive_picker_modal.vue](../app/javascript/template_builder/google_drive_picker_modal.vue)
- [app/javascript/template_builder/import_list.vue](../app/javascript/template_builder/import_list.vue)
- [app/javascript/template_builder/logo.vue](../app/javascript/template_builder/logo.vue)
- [app/javascript/template_builder/mobile_drawer.vue](../app/javascript/template_builder/mobile_drawer.vue)
- [app/javascript/template_builder/page_context_menu.vue](../app/javascript/template_builder/page_context_menu.vue)
- [app/javascript/template_builder/payment_settings.vue](../app/javascript/template_builder/payment_settings.vue)
- [app/javascript/template_builder/preview.vue](../app/javascript/template_builder/preview.vue)
- [app/javascript/template_builder/replace.vue](../app/javascript/template_builder/replace.vue)
- [app/javascript/template_builder/revisions_modal.vue](../app/javascript/template_builder/revisions_modal.vue)
- [app/javascript/template_builder/search.vue](../app/javascript/template_builder/search.vue)
- [app/javascript/template_builder/selection_context_menu.vue](../app/javascript/template_builder/selection_context_menu.vue)
- [app/javascript/template_builder/upload.vue](../app/javascript/template_builder/upload.vue)

**app/views/accounts**

- [app/views/accounts/show.html.erb](../app/views/accounts/show.html.erb)

**app/views/api_settings**

- [app/views/api_settings/index.html.erb](../app/views/api_settings/index.html.erb)

**app/views/devise/passwords**

- [app/views/devise/passwords/edit.html.erb](../app/views/devise/passwords/edit.html.erb)
- [app/views/devise/passwords/new.html.erb](../app/views/devise/passwords/new.html.erb)

**app/views/devise/sessions**

- [app/views/devise/sessions/new.html.erb](../app/views/devise/sessions/new.html.erb)
- [app/views/devise/sessions/otp.html.erb](../app/views/devise/sessions/otp.html.erb)

**app/views/email_smtp_settings**

- [app/views/email_smtp_settings/index.html.erb](../app/views/email_smtp_settings/index.html.erb)

**app/views/errors**

- [app/views/errors/404.html](../app/views/errors/404.html)
- [app/views/errors/422.html](../app/views/errors/422.html)
- [app/views/errors/500.html](../app/views/errors/500.html)

**app/views/esign_settings**

- [app/views/esign_settings/show.html.erb](../app/views/esign_settings/show.html.erb)

**app/views/icons**

- [app/views/icons/_start.html.erb](../app/views/icons/_start.html.erb)
- [app/views/icons/_terminal.html.erb](../app/views/icons/_terminal.html.erb)
- [app/views/icons/_zoom_check.html.erb](../app/views/icons/_zoom_check.html.erb)

**app/views/invitations**

- [app/views/invitations/edit.html.erb](../app/views/invitations/edit.html.erb)

**app/views/layouts**

- [app/views/layouts/_head_tags.html.erb](../app/views/layouts/_head_tags.html.erb)
- [app/views/layouts/application.html.erb](../app/views/layouts/application.html.erb)
- [app/views/layouts/form.html.erb](../app/views/layouts/form.html.erb)
- [app/views/layouts/plain.html.erb](../app/views/layouts/plain.html.erb)

**app/views/mcp_settings**

- [app/views/mcp_settings/index.html.erb](../app/views/mcp_settings/index.html.erb)
- [app/views/mcp_settings/new.html.erb](../app/views/mcp_settings/new.html.erb)

**app/views/mfa_setup**

- [app/views/mfa_setup/edit.html.erb](../app/views/mfa_setup/edit.html.erb)
- [app/views/mfa_setup/show.html.erb](../app/views/mfa_setup/show.html.erb)

**app/views/newsletters**

- [app/views/newsletters/show.html.erb](../app/views/newsletters/show.html.erb)

**app/views/notifications_settings**

- [app/views/notifications_settings/index.html.erb](../app/views/notifications_settings/index.html.erb)

**app/views/pages**

- [app/views/pages/landing.html.erb](../app/views/pages/landing.html.erb)

**app/views/personalization_settings**

- [app/views/personalization_settings/show.html.erb](../app/views/personalization_settings/show.html.erb)

**app/views/profile**

- [app/views/profile/index.html.erb](../app/views/profile/index.html.erb)

**app/views/pwa**

- [app/views/pwa/manifest.json.erb](../app/views/pwa/manifest.json.erb)

**app/views/reveal_access_token**

- [app/views/reveal_access_token/show.html.erb](../app/views/reveal_access_token/show.html.erb)

**app/views/search**

- [app/views/search/_row.html.erb](../app/views/search/_row.html.erb)
- [app/views/search/index.html.erb](../app/views/search/index.html.erb)

**app/views/send_submission_email**

- [app/views/send_submission_email/success.html.erb](../app/views/send_submission_email/success.html.erb)

**app/views/settings**

- [app/views/settings/index.html.erb](../app/views/settings/index.html.erb)

**app/views/setup**

- [app/views/setup/index.html.erb](../app/views/setup/index.html.erb)

**app/views/shared**

- [app/views/shared/_field_error.html.erb](../app/views/shared/_field_error.html.erb)
- [app/views/shared/_flash.html.erb](../app/views/shared/_flash.html.erb)
- [app/views/shared/_html_modal.html.erb](../app/views/shared/_html_modal.html.erb)
- [app/views/shared/_meta.html.erb](../app/views/shared/_meta.html.erb)
- [app/views/shared/_navbar.html.erb](../app/views/shared/_navbar.html.erb)
- [app/views/shared/_pagination.html.erb](../app/views/shared/_pagination.html.erb)
- [app/views/shared/_settings_nav.html.erb](../app/views/shared/_settings_nav.html.erb)
- [app/views/shared/_turbo_drawer.html.erb](../app/views/shared/_turbo_drawer.html.erb)
- [app/views/shared/_turbo_modal.html.erb](../app/views/shared/_turbo_modal.html.erb)
- [app/views/shared/_turbo_modal_large.html.erb](../app/views/shared/_turbo_modal_large.html.erb)

**app/views/sms_settings**

- [app/views/sms_settings/index.html.erb](../app/views/sms_settings/index.html.erb)

**app/views/sso_settings**

- [app/views/sso_settings/index.html.erb](../app/views/sso_settings/index.html.erb)

**app/views/start_form**

- [app/views/start_form/_docuseal_logo.html.erb](../app/views/start_form/_docuseal_logo.html.erb)
- [app/views/start_form/_policy.html.erb](../app/views/start_form/_policy.html.erb)
- [app/views/start_form/completed.html.erb](../app/views/start_form/completed.html.erb)
- [app/views/start_form/email_verification.html.erb](../app/views/start_form/email_verification.html.erb)
- [app/views/start_form/error.html.erb](../app/views/start_form/error.html.erb)
- [app/views/start_form/private.html.erb](../app/views/start_form/private.html.erb)
- [app/views/start_form/show.html.erb](../app/views/start_form/show.html.erb)

**app/views/storage_settings**

- [app/views/storage_settings/index.html.erb](../app/views/storage_settings/index.html.erb)

**app/views/submission_events**

- [app/views/submission_events/index.html.erb](../app/views/submission_events/index.html.erb)

**app/views/submissions**

- [app/views/submissions/_error.html.erb](../app/views/submissions/_error.html.erb)
- [app/views/submissions/_logo.html.erb](../app/views/submissions/_logo.html.erb)
- [app/views/submissions/_search.html.erb](../app/views/submissions/_search.html.erb)
- [app/views/submissions/show.html.erb](../app/views/submissions/show.html.erb)

**app/views/submissions_archived**

- [app/views/submissions_archived/index.html.erb](../app/views/submissions_archived/index.html.erb)

**app/views/submissions_dashboard**

- [app/views/submissions_dashboard/index.html.erb](../app/views/submissions_dashboard/index.html.erb)

**app/views/submissions_export**

- [app/views/submissions_export/new.html.erb](../app/views/submissions_export/new.html.erb)

**app/views/submissions_filters**

- [app/views/submissions_filters/author.html.erb](../app/views/submissions_filters/author.html.erb)
- [app/views/submissions_filters/completed_at.html.erb](../app/views/submissions_filters/completed_at.html.erb)
- [app/views/submissions_filters/created_at.html.erb](../app/views/submissions_filters/created_at.html.erb)
- [app/views/submissions_filters/folder.html.erb](../app/views/submissions_filters/folder.html.erb)
- [app/views/submissions_filters/status.html.erb](../app/views/submissions_filters/status.html.erb)

**app/views/submissions_preview**

- [app/views/submissions_preview/completed.html.erb](../app/views/submissions_preview/completed.html.erb)

**app/views/submit_form**

- [app/views/submit_form/_docuseal_logo.html.erb](../app/views/submit_form/_docuseal_logo.html.erb)
- [app/views/submit_form/archived.html.erb](../app/views/submit_form/archived.html.erb)
- [app/views/submit_form/awaiting.html.erb](../app/views/submit_form/awaiting.html.erb)
- [app/views/submit_form/completed.html.erb](../app/views/submit_form/completed.html.erb)
- [app/views/submit_form/declined.html.erb](../app/views/submit_form/declined.html.erb)
- [app/views/submit_form/delegated.html.erb](../app/views/submit_form/delegated.html.erb)
- [app/views/submit_form/email_2fa.html.erb](../app/views/submit_form/email_2fa.html.erb)
- [app/views/submit_form/expired.html.erb](../app/views/submit_form/expired.html.erb)
- [app/views/submit_form/show.html.erb](../app/views/submit_form/show.html.erb)
- [app/views/submit_form/success.html.erb](../app/views/submit_form/success.html.erb)

**app/views/submit_form_draw_signature**

- [app/views/submit_form_draw_signature/show.html.erb](../app/views/submit_form_draw_signature/show.html.erb)

**app/views/template_folders**

- [app/views/template_folders/_folder.html.erb](../app/views/template_folders/_folder.html.erb)
- [app/views/template_folders/_shared_folder.html.erb](../app/views/template_folders/_shared_folder.html.erb)
- [app/views/template_folders/edit.html.erb](../app/views/template_folders/edit.html.erb)
- [app/views/template_folders/show.html.erb](../app/views/template_folders/show.html.erb)

**app/views/templates**

- [app/views/templates/_dropzone.html.erb](../app/views/templates/_dropzone.html.erb)
- [app/views/templates/_submission.html.erb](../app/views/templates/_submission.html.erb)
- [app/views/templates/_template.html.erb](../app/views/templates/_template.html.erb)
- [app/views/templates/show.html.erb](../app/views/templates/show.html.erb)

**app/views/templates_archived**

- [app/views/templates_archived/index.html.erb](../app/views/templates_archived/index.html.erb)

**app/views/templates_archived_submissions**

- [app/views/templates_archived_submissions/index.html.erb](../app/views/templates_archived_submissions/index.html.erb)

**app/views/templates_code_modal**

- [app/views/templates_code_modal/show.html.erb](../app/views/templates_code_modal/show.html.erb)

**app/views/templates_dashboard**

- [app/views/templates_dashboard/index.html.erb](../app/views/templates_dashboard/index.html.erb)

**app/views/templates_folders**

- [app/views/templates_folders/edit.html.erb](../app/views/templates_folders/edit.html.erb)

**app/views/templates_form_preview**

- [app/views/templates_form_preview/show.html.erb](../app/views/templates_form_preview/show.html.erb)

**app/views/templates_preferences**

- [app/views/templates_preferences/show.html.erb](../app/views/templates_preferences/show.html.erb)

**app/views/templates_share_link**

- [app/views/templates_share_link/show.html.erb](../app/views/templates_share_link/show.html.erb)

**app/views/templates_share_link_qr**

- [app/views/templates_share_link_qr/_logo.html.erb](../app/views/templates_share_link_qr/_logo.html.erb)
- [app/views/templates_share_link_qr/show.html.erb](../app/views/templates_share_link_qr/show.html.erb)

**app/views/templates_shared**

- [app/views/templates_shared/index.html.erb](../app/views/templates_shared/index.html.erb)

**app/views/templates_uploads**

- [app/views/templates_uploads/show.html.erb](../app/views/templates_uploads/show.html.erb)

**app/views/users**

- [app/views/users/index.html.erb](../app/views/users/index.html.erb)

**app/views/verify_pdf_signature**

- [app/views/verify_pdf_signature/_result.html.erb](../app/views/verify_pdf_signature/_result.html.erb)

**app/views/webhook_events**

- [app/views/webhook_events/_drawer_events.html.erb](../app/views/webhook_events/_drawer_events.html.erb)
- [app/views/webhook_events/show.html.erb](../app/views/webhook_events/show.html.erb)

**app/views/webhook_hmac**

- [app/views/webhook_hmac/show.html.erb](../app/views/webhook_hmac/show.html.erb)

**app/views/webhook_secret**

- [app/views/webhook_secret/show.erb](../app/views/webhook_secret/show.erb)

**app/views/webhook_settings**

- [app/views/webhook_settings/index.html.erb](../app/views/webhook_settings/index.html.erb)
- [app/views/webhook_settings/new.html.erb](../app/views/webhook_settings/new.html.erb)
- [app/views/webhook_settings/show.html.erb](../app/views/webhook_settings/show.html.erb)

**Root frontend configuration**

- [tailwind.config.js](../tailwind.config.js)
- [tailwind.form.config.js](../tailwind.form.config.js)

### New/untracked presentation files (31 total, including the four dashboard files above)

This list includes supplied Phase 1 assets retained in the working tree.

**app/javascript/elements**

- [app/javascript/elements/vg_navigation.js](../app/javascript/elements/vg_navigation.js)

**app/javascript/fonts/inter**

- [app/javascript/fonts/inter/LICENSE](../app/javascript/fonts/inter/LICENSE)
- [app/javascript/fonts/inter/inter-latin-300-normal.woff2](../app/javascript/fonts/inter/inter-latin-300-normal.woff2)
- [app/javascript/fonts/inter/inter-latin-400-normal.woff2](../app/javascript/fonts/inter/inter-latin-400-normal.woff2)
- [app/javascript/fonts/inter/inter-latin-500-normal.woff2](../app/javascript/fonts/inter/inter-latin-500-normal.woff2)
- [app/javascript/fonts/inter/inter-latin-700-normal.woff2](../app/javascript/fonts/inter/inter-latin-700-normal.woff2)

**app/javascript/styles**

- [app/javascript/styles/vg-components.scss](../app/javascript/styles/vg-components.scss)
- [app/javascript/styles/vg-fonts.scss](../app/javascript/styles/vg-fonts.scss)
- [app/javascript/styles/vg-shell.scss](../app/javascript/styles/vg-shell.scss)
- [app/javascript/styles/vg-tokens.scss](../app/javascript/styles/vg-tokens.scss)
- [app/javascript/styles/vg-workspaces.scss](../app/javascript/styles/vg-workspaces.scss)

**app/views/shared**

- [app/views/shared/_profile_menu.html.erb](../app/views/shared/_profile_menu.html.erb)
- [app/views/shared/_vg_brand.html.erb](../app/views/shared/_vg_brand.html.erb)
- [app/views/shared/_vg_report_summary.html.erb](../app/views/shared/_vg_report_summary.html.erb)
- [app/views/shared/_vg_sidebar.html.erb](../app/views/shared/_vg_sidebar.html.erb)
- [app/views/shared/_vg_template_summary.html.erb](../app/views/shared/_vg_template_summary.html.erb)
- [app/views/shared/_vg_topbar.html.erb](../app/views/shared/_vg_topbar.html.erb)

**docs**

- [docs/vg-ui-audit.md](../docs/vg-ui-audit.md)
- [docs/vg-ui-report.md](../docs/vg-ui-report.md)

**public/branding/fonts**

- [public/branding/fonts/LICENSE](../public/branding/fonts/LICENSE)
- [public/branding/fonts/inter-latin-400-normal.woff2](../public/branding/fonts/inter-latin-400-normal.woff2)
- [public/branding/fonts/inter-latin-500-normal.woff2](../public/branding/fonts/inter-latin-500-normal.woff2)
- [public/branding/fonts/inter-latin-700-normal.woff2](../public/branding/fonts/inter-latin-700-normal.woff2)

**public/branding**

- [public/branding/vg-icon-192.png](../public/branding/vg-icon-192.png)
- [public/branding/vg-monogram.svg](../public/branding/vg-monogram.svg)
- [public/branding/vg-static.css](../public/branding/vg-static.css)
- [public/branding/vg-wordmark.svg](../public/branding/vg-wordmark.svg)

## Branding consistency corrections — 10 December 2026

The reviewed customer-facing corrections are implemented in the working tree. Full acceptance remains pending successful authenticated browser verification. The existing Docker image and running application were not updated or deployed during this correction run.

### Corrected presentation

- Primary labels now use Venture Global in onboarding, the printable QR heading, landing copy, page titles/metadata, invitation email subject/body, password-recovery email signature and default email sender display name. The sender address and SMTP configuration are unchanged.
- Profile and self-hosted settings navigation no longer contain Console shortcuts. Customer Plans/Upgrade, AI chat, GitHub-star, Discord, mobile-app and vendor-support promotions were removed. Local Settings, profile, verification, sign-out, Test Mode and their existing permission checks remain.
- Reminder, personalization, SMS, SSO, bulk-send, embedding, formula/condition and locked editor-field promotions now use neutral availability presentation. Unavailable SMS actions and editor cards are disabled. Existing role options, account toggles and certificate actions remain disabled where previously restricted. Editor entitlement guards, form actions and SDK snippets are preserved.
- 126 Rails translation values and 28 editor translation values were updated. Existing translation keys, interpolation parameter sets, aliases and English fallback behavior are unchanged across all 22 locale entries, including regional aliases. The seven fully translated editor dictionaries retain their existing keys.
- Browser/Apple icons, the fallback SVG/logo assets and the 800×800 social preview were regenerated directly from the unchanged temporary VG monogram and wordmark. No official artwork, service, email address, social handle or legal destination was invented. Existing PWA branding and placeholder source assets remain unchanged.
- Metadata no longer assigns the DocuSeal Twitter account to Venture Global. Page-title suffix normalization supports both the legacy suffix and the new VG suffix without duplicated product names.

### Validation for this correction run

| Check | Result | Evidence / limit |
| --- | --- | --- |
| Rails-aware ERB compilation | 425 templates passed, zero syntax errors | Current views copied into an isolated container temporary directory; two changed mailers also passed Ruby compilation |
| Vue template compilation | All 5 changed components passed | Current SFC compiler; editor script blocks are unchanged |
| JavaScript syntax and ESLint | Passed for changed frontend files; service-worker syntax passed | Non-fixing ESLint invocation; the completion component's unused promotional icons were removed |
| SCSS compilation | Both application and form bundles passed | Existing styles and palette unchanged |
| Production Webpack build | Passed, 16 warnings | `tmp/vg-branding-webpack.log`; Sass import deprecations and bundle-size warnings; uses the pre-existing dependency installation |
| Translation preservation | Passed | `tmp/vg-branding-source-results.json`; original/current keys and interpolation sets compared, provider/legal/attribution values preserved |
| Restriction preservation | Passed within test coverage | Actual unavailable formula/condition handlers displayed neutral alerts without saving/emitting; editor conditions and disabled role/account/certificate controls checked |
| Read-only Rails requests | 7/7 passed | Sign-in, recovery, templates, settings, account, users and e-signature; existing user in a non-persistent Warden test context; database writes prohibited |
| Desktop/mobile rendered-page inspection | 14/14 passed | 1440×1000 and 390×844; current production assets; no horizontal overflow or JavaScript page errors; attribution visible and vendor shortcuts absent |
| Preserved files/contracts | Passed | Controllers, models, routes, database files, library logic, configuration, licensing/authentication/API code and original attribution files unchanged |
| Whitespace | `git diff --check` passed | Current working-tree diff |

Rendered requests are in `tmp/vg-branding-rendered`. Screenshots and structured browser results are in `tmp/vg-branding-browser`. The browser inspected isolated rendered responses using the current build; it did not establish an application login session. No real document was signed, email sent, account/settings update submitted or data record created. No running application source, deployment configuration or container image was replaced.

### Remaining visible DocuSeal references and their purpose

| Remaining reference | Location / surface | Reason retained |
| --- | --- | --- |
| Powered by DocuSeal and original product link | `shared/_powered_by`, `shared/_attribution`; management/authentication/public/signing footers | `LICENSE_ADDITIONAL_TERMS` requires original attribution in interactive interfaces |
| Signing completion and printable QR footer attribution | `submission_form/completed.vue`; `templates_share_link_qr/_branding` | Original attribution retained independently of primary VG branding |
| Sent using DocuSeal email attribution | `shared/_email_attribution` and mailer layout | Required/original attribution retained; invitation/reset primary display uses VG |
| `info@docuseal.com` default sender address | `app/mailers/application_mailer.rb` | Only the display name changed; no approved replacement address and no SMTP/routing changes permitted; configured delivery interception remains intact |
| DocuSeal Trusted Signature and provider tooltip | `esign_settings/_default_signature_row`; localized provider descriptions | Actual certificate-provider identity must remain accurate; unavailable default action remains disabled |
| DocuSeal Self-Host Autogenerated certificate name | `EsignSettingsController::DEFAULT_CERT_NAME`, certificate details | Existing certificate identification; controller/certificate behavior preserved |
| Authenticator issuer DocuSeal | MFA setup / authenticator apps | Authentication metadata explicitly preserved |
| PDF Creator, Signed with DocuSeal.com, audit PDF logo/name/link and DocuSeal stamp | Existing signing/audit/document generators and `lib/pdf_icons` | Signing/document metadata, contents and behavior explicitly preserved |
| `X-Docuseal-Signature`, `@docuseal/*`, `DocusealForm`, `docuseal-form` and MCP `docuseal` configuration/server identity | HMAC settings, embed snippets, MCP settings/client protocol | Working webhook, SDK and protocol identifiers; branding changes would break contracts |
| Electronic-signature disclosure destination | `submission_form/signature_step.vue` | Existing legal/signing reference; no approved replacement content or URL; component unchanged |
| Upstream source repository | Landing page Open Source section | Technical/source attribution rather than a GitHub-star or customer-support promotion |
| Upstream API reference | API settings Full API Reference link | Functional technical documentation retained; no approved replacement reference |
| Multitenant API/embedding integration links | Conditional settings links | Existing functional integration destinations retained under their original permission checks; not shown in self-hosted customer navigation |
| Controller-generated Upgrade to Pro embedded placeholder and vendor console link | `EmbedScriptsController::DUMMY_SCRIPT`, `/js/...` embedded components | **Known remaining presentation limitation:** the placeholder is generated entirely inside a controller, which this request expressly prohibits modifying |
| Pro Edition/pricing error message | `ErrorsController::ENTERPRISE_FEATURE_MESSAGE` | Existing API response contract expressly preserved |

Unused vendor licensing/billing, release, attribution and provider vocabulary remains in the translation catalog where no current local customer UI call site exists. Upstream documentation, license/copyright notices, editor identifiers/storage keys, webpack namespaces and other internal technical references remain. The unused original inline `shared/_logo` is no longer called by `shared/_title`; active browser/logo assets now use the VG placeholder.

### Remaining limitations

Successful password login and authenticated live-browser acceptance are unverified. Multitenant licensing scenarios, native-app flows, real email delivery, settings saves and full editor/signing regressions were not exercised. The controller-generated embedded sales placeholder remains unchanged under the strict controller boundary. No new deployment was performed, so the existing running image retains its previous assets until a separately authorized build/deployment. A clean dependency installation from the locked Yarn tree was not attempted; the existing dependency tree was used.

### Modified files in this correction run

54 tracked files changed. Production bundles and verification artifacts are generated/ignored workspace files.

- [app/javascript/elements/emails_textarea.js](../app/javascript/elements/emails_textarea.js)
- [app/javascript/submission_form/completed.vue](../app/javascript/submission_form/completed.vue)
- [app/javascript/template_builder/conditions_modal.vue](../app/javascript/template_builder/conditions_modal.vue)
- [app/javascript/template_builder/fields.vue](../app/javascript/template_builder/fields.vue)
- [app/javascript/template_builder/formula_modal.vue](../app/javascript/template_builder/formula_modal.vue)
- [app/javascript/template_builder/i18n.js](../app/javascript/template_builder/i18n.js)
- [app/javascript/template_builder/payment_settings.vue](../app/javascript/template_builder/payment_settings.vue)
- [app/mailers/application_mailer.rb](../app/mailers/application_mailer.rb)
- [app/mailers/user_mailer.rb](../app/mailers/user_mailer.rb)
- [app/views/accounts/show.html.erb](../app/views/accounts/show.html.erb)
- [app/views/devise/mailer/reset_password_instructions.html.erb](../app/views/devise/mailer/reset_password_instructions.html.erb)
- [app/views/esign_settings/_default_signature_row.html.erb](../app/views/esign_settings/_default_signature_row.html.erb)
- [app/views/layouts/_head_tags.html.erb](../app/views/layouts/_head_tags.html.erb)
- [app/views/layouts/application.html.erb](../app/views/layouts/application.html.erb)
- [app/views/layouts/form.html.erb](../app/views/layouts/form.html.erb)
- [app/views/layouts/plain.html.erb](../app/views/layouts/plain.html.erb)
- [app/views/notifications_settings/_reminder_placeholder.html.erb](../app/views/notifications_settings/_reminder_placeholder.html.erb)
- [app/views/pages/landing.html.erb](../app/views/pages/landing.html.erb)
- [app/views/personalization_settings/_logo_placeholder.html.erb](../app/views/personalization_settings/_logo_placeholder.html.erb)
- [app/views/shared/_github.html.erb](../app/views/shared/_github.html.erb)
- [app/views/shared/_github_button.html.erb](../app/views/shared/_github_button.html.erb)
- [app/views/shared/_html_title.html.erb](../app/views/shared/_html_title.html.erb)
- [app/views/shared/_meta.html.erb](../app/views/shared/_meta.html.erb)
- [app/views/shared/_mobile_app_alert.html.erb](../app/views/shared/_mobile_app_alert.html.erb)
- [app/views/shared/_navbar.html.erb](../app/views/shared/_navbar.html.erb)
- [app/views/shared/_navbar_buttons.html.erb](../app/views/shared/_navbar_buttons.html.erb)
- [app/views/shared/_profile_menu.html.erb](../app/views/shared/_profile_menu.html.erb)
- [app/views/shared/_settings_nav.html.erb](../app/views/shared/_settings_nav.html.erb)
- [app/views/shared/_title.html.erb](../app/views/shared/_title.html.erb)
- [app/views/shared/_vg_sidebar.html.erb](../app/views/shared/_vg_sidebar.html.erb)
- [app/views/shared/_vg_topbar.html.erb](../app/views/shared/_vg_topbar.html.erb)
- [app/views/sms_settings/_placeholder.html.erb](../app/views/sms_settings/_placeholder.html.erb)
- [app/views/sso_settings/_placeholder.html.erb](../app/views/sso_settings/_placeholder.html.erb)
- [app/views/submissions/_bulk_send_placeholder.html.erb](../app/views/submissions/_bulk_send_placeholder.html.erb)
- [app/views/submissions/_email_form.html.erb](../app/views/submissions/_email_form.html.erb)
- [app/views/submissions/_send_sms_button.html.erb](../app/views/submissions/_send_sms_button.html.erb)
- [app/views/templates/_embedding.html.erb](../app/views/templates/_embedding.html.erb)
- [app/views/templates_code_modal/_placeholder.html.erb](../app/views/templates_code_modal/_placeholder.html.erb)
- [app/views/templates_share_link_qr/_logo.html.erb](../app/views/templates_share_link_qr/_logo.html.erb)
- [app/views/user_mailer/invitation_email.html.erb](../app/views/user_mailer/invitation_email.html.erb)
- [app/views/users/_role_select.html.erb](../app/views/users/_role_select.html.erb)
- [config/locales/i18n.yml](../config/locales/i18n.yml)
- [docs/vg-ui-report.md](../docs/vg-ui-report.md)
- [public/apple-icon-180x180.png](../public/apple-icon-180x180.png)
- [public/apple-touch-icon-precomposed.png](../public/apple-touch-icon-precomposed.png)
- [public/apple-touch-icon.png](../public/apple-touch-icon.png)
- [public/favicon-16x16.png](../public/favicon-16x16.png)
- [public/favicon-32x32.png](../public/favicon-32x32.png)
- [public/favicon-96x96.png](../public/favicon-96x96.png)
- [public/favicon.ico](../public/favicon.ico)
- [public/favicon.svg](../public/favicon.svg)
- [public/logo.svg](../public/logo.svg)
- [public/preview.png](../public/preview.png)
- [public/service-worker.js](../public/service-worker.js)
