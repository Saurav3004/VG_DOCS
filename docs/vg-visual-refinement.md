# Venture Global visual refinement

Implemented locally on 10 December 2026 following the complete [repository instructions](../AGENTS.md), [design specification](../design.md), the Sentry screenshot supplied in chat, and the user's explicit approval. The screenshot remains an external visual reference.

The shared wordmark now displays uppercase VENTURE in #2B3240 and GLOBAL in #EF3415 on one line. It embeds the existing self-hosted Inter 400/500 assets so SVG images render consistently in Rails, standalone pages and previews. The existing compact VG icon remains in locations with limited space. Changed branding URLs are versioned because the existing production static-file policy caches them for six months; cache configuration is unchanged.

The five approved stages are implemented through the existing VG system:

1. White inset sidebar, muted icons, pale active navigation, red indicator, quieter desktop topbar, consistent radii and restrained shadows.
2. Dashboard cards, templates/folders, submissions, tables, search, empty states and mobile control grouping. Analytics retain the specified pt scale and current-page datasets.
3. Settings section hierarchy, responsive settings grid, form controls, table headers, dialogs and tooltips. Grid spacing and hidden-tooltip overflow were corrected across account, users, API and webhook pages.
4. Authentication, public panels, completion, landing and static errors share the same surfaces. Editor controls use the VG surface token instead of the old beige default. Document pages, dynamic document styling, field geometry and signature canvases are unchanged.
5. Production build, source checks, read-only Rails rendering, isolated desktop/mobile browser checks and live anonymous application checks completed as described below.

The mobile sidebar changes visibility immediately while its transform animates. This lets the existing, unchanged navigation code focus the first link and restore focus after Escape. Original action URLs, hidden fields, hooks, permission checks, restrictions and required attribution remain. No dependencies, controllers, models, mailers, routes, APIs, schema, database records, business logic or infrastructure configuration were changed. No upload, settings update, email send or signature submission was performed for testing.

## Validation and evidence

| Check | Result | Evidence and limit |
| --- | --- | --- |
| Production Webpack/Shakapacker build | Passed, exit 0; 16 warnings | [Final log](../tmp/vg-refinement-webpack-final.log). Sass deprecations and bundle sizes; existing dynamic Tailwind content warning. Existing dependency tree used. |
| Exact palette and protected source | Passed | [Source results](../tmp/vg-refinement-source-results.json). All 37 palette values unchanged; editor/signer geometry and logic, navigation logic, attribution and QR print geometry preserved. Application JS differs only in the editor's presentation background value. |
| SCSS, Vue and syntax | Passed | Both SCSS bundles and all 73 Vue templates compiled. Tailwind configuration syntax and `git diff --check` passed. |
| ESLint | Application passed; no new violations | [Lint results](../tmp/vg-refinement-lint-results.json). Tailwind configuration still has 25 pre-existing `object-property-newline` errors; diagnostic rules, messages and locations match HEAD. |
| Rails-aware ERB compilation | Passed, 425 templates | Current views compiled in a temporary directory in the existing local Rails container. |
| Read-only Rails requests | Passed, 23/23 | [Rendered results](../tmp/vg-refinement-rendered/results.json). Existing user supplied to an ephemeral Warden test context where needed; database writes prohibited. This is not a browser login. |
| Isolated browser with final production assets | Passed, 64/64 | [Browser results](../tmp/vg-refinement-screenshots/results.json). 26 pages at 1440 and 390 pixels plus selected 1024/768/320 breakpoint checks. No page overflow or JavaScript page errors. Analytics typography, wordmark bounds, profile dropdown and mobile focus/Escape checks passed. |
| Actual running local application | Passed, 16/16 | [Live results](../tmp/vg-refinement-live/results.json). Sign-in, recovery, landing, existing completion and 404 pages at desktop/mobile sizes, plus protected-route redirects. Anonymous GET requests only; non-GET and external traffic blocked. |

The existing local Rails container was started and updated with current presentation views, branding and compiled frontend assets, then restarted to clear cached views. Docker configuration and the image were not rebuilt. Everything remains local; no Azure or other cloud deployment was performed. The local application is available at http://localhost:3000.

## Screenshots

There are 53 isolated-preview screenshots and 10 live-public-page screenshots. The [artifact manifest](../tmp/vg-refinement-artifacts.json) lists all verification scripts, outputs and production entrypoint assets.

- [Desktop dashboard](../tmp/vg-refinement-screenshots/dashboard-templates-1440.png)
- [Mobile dashboard](../tmp/vg-refinement-screenshots/dashboard-submissions-390.png)
- [Mobile sidebar](../tmp/vg-refinement-screenshots/navigation-390.png)
- [Account](../tmp/vg-refinement-screenshots/account-1440.png)
- [Users](../tmp/vg-refinement-screenshots/users-1440.png)
- [Editor with an existing document](../tmp/vg-refinement-screenshots/editor-1440.png)
- [Template dialog](../tmp/vg-refinement-screenshots/new-template-dialog-1440.png)
- [Actual local sign-in, mobile](../tmp/vg-refinement-live/sign-in-390.png)
- [Actual local completion, desktop](../tmp/vg-refinement-live/completion-1440.png)

Isolated screenshots display fresh Rails responses with the current production assets. They do not demonstrate a successful authenticated browser session or completed workflow. Live screenshots demonstrate the public pages of the running local application.

## Remaining limitations

Full visual acceptance remains pending authenticated live-browser workflow checks. Successful password login/logout, upload/create/save, filters and pagination through a live authenticated session, settings updates, email delivery, editor drag/save and actual signing were not exercised. No unfinished signer record was available; the existing completed state was checked without resubmitting it. Native, multitenant, locale-specific and every conditional state remain unverified. A clean install from the locked Yarn dependency tree was not performed.

The existing controller-generated embedded sales placeholder remains outside the permitted UI-only boundary, as documented in the [previous branding report](vg-ui-report.md). Required DocuSeal attribution, provider names, SDK/webhook identifiers and PDF metadata remain intact.

## Complete project-file list

21 existing tracked files were modified and this report was added (22 project files total). The user's AGENTS.md and design.md were left untouched. Generated/ignored production bundles are in public/packs; verification scripts and artifacts are under tmp/vg-refinement-* and listed in the artifact manifest.

- [app/javascript/application.js](../app/javascript/application.js)
- [app/javascript/styles/vg-components.scss](../app/javascript/styles/vg-components.scss)
- [app/javascript/styles/vg-shell.scss](../app/javascript/styles/vg-shell.scss)
- [app/javascript/styles/vg-tokens.scss](../app/javascript/styles/vg-tokens.scss)
- [app/javascript/styles/vg-workspaces.scss](../app/javascript/styles/vg-workspaces.scss)
- [app/views/errors/404.html](../app/views/errors/404.html)
- [app/views/errors/422.html](../app/views/errors/422.html)
- [app/views/errors/500.html](../app/views/errors/500.html)
- [app/views/personalization_settings/show.html.erb](../app/views/personalization_settings/show.html.erb)
- [app/views/settings/index.html.erb](../app/views/settings/index.html.erb)
- [app/views/shared/_html_modal.html.erb](../app/views/shared/_html_modal.html.erb)
- [app/views/shared/_meta.html.erb](../app/views/shared/_meta.html.erb)
- [app/views/shared/_search_input.html.erb](../app/views/shared/_search_input.html.erb)
- [app/views/shared/_vg_brand.html.erb](../app/views/shared/_vg_brand.html.erb)
- [app/views/shared/_vg_sidebar.html.erb](../app/views/shared/_vg_sidebar.html.erb)
- [app/views/templates_share_link_qr/_logo.html.erb](../app/views/templates_share_link_qr/_logo.html.erb)
- [app/views/templates_share_link_qr/show.html.erb](../app/views/templates_share_link_qr/show.html.erb)
- [public/branding/vg-static.css](../public/branding/vg-static.css)
- [public/branding/vg-wordmark.svg](../public/branding/vg-wordmark.svg)
- [public/preview.png](../public/preview.png)
- [tailwind.config.js](../tailwind.config.js)
- [docs/vg-visual-refinement.md](vg-visual-refinement.md)
