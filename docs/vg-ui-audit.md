# Venture Global UI audit and delivery checklist

Audit completed before implementation on 9 December 2026. The supplied prompt is the available design specification; no separate design PDF or approved logo artwork is in the repository. Existing SVGs explicitly identify themselves as temporary typographic placeholders.

## Architecture and baseline

Rails/ERB, Turbo custom elements, Vue 3, Tailwind 3, DaisyUI 3, SCSS and Shakapacker are retained. The working tree already contained Phase 1/2 UI changes and unrelated Docker/local-data changes; preserve those unrelated changes. No AGENTS.md was found in the workspace or its parent.

All view and editor/signer component files were scanned. Routes and layout selections were inspected. Three layouts need the same theme: application (management/authentication), plain (editor, submission detail, previews and standalone dialogs), and form (public signing/start/completion). Turbo frames fetch fragments without their layout: shared dialogs and reusable partials need their own presentation scope.

Phase 1 supplies all 37 exact colors and four self-hosted Inter weights. Phase 2 enables a sidebar/authentication shell only on selected screens. Management content is deliberately outside `vg-ui`, leaving many old controls intact. Plain/form layouts still select `docuseal`. Tailwind retains the purple/beige default theme and default gray utilities. Legacy base textarea rules use pill corners. Tables, stacked mobile rows, tabs, dropdowns, switches, loaders and tooltips lack a complete common component treatment. Editor and signer Vue panels have no VG scope; PDF/document and signature content must stay outside typographic/layout selectors.

## Screen inventory and implementation checklist

| Area | Screens / entry points | Baseline | Work |
| --- | --- | --- | --- |
| Shell | Application layout, navbar, sidebar, topbar, profile, native navbar | Partial VG | [x] Complete shared shell/theme, page typography and responsive controls |
| Authentication | Login, OTP, recovery, reset, setup | Partial VG | [x] Consolidate components |
| Onboarding | Invitation acceptance, MFA setup/new/edit/show | Original | [x] VG panel and shared dialogs |
| Dashboard | Root delegates to templates/submissions dashboard | Partial VG | [x] Analytics summary using loaded records only; explicitly page-scoped |
| Templates | Dashboard, archived, shared, folders, detail and archived submissions | Partial VG | [x] Cards, headers, actions, filters, empty states, pagination |
| Template dialogs | Create/upload/clone, folder edit/move, preferences, share link/QR, embedding, export, prefillable fields | Original components | [x] Shared VG dialog/control treatment |
| Editor | Template edit, revisions, field/recipient/properties controls, document tools, menus, mobile drawer | Original | [x] Scoped control/panel presentation; retain canvas/drag/state |
| Submissions | Dashboard, archived, detail, recipients, events, preview, search | Mixed | [x] Shared rows, status, actions and detail toolbar |
| Submission dialogs | Create, send by email/SMS/link/list, variables, recipient edit, filters, export | Original | [x] Shared VG forms, dialogs, dropdowns |
| Signer | Signing document, step panel, signature/initial/image/attachment/date/phone/number/payment/verification/invite controls | Original | [x] Surrounding presentation only |
| Public start | Start, private, email verification, error, completed | Original | [x] VG brand and public panels |
| Signer states | Completed, awaiting, archived, expired, declined, delegated, email 2FA, success, preview completed, mobile draw | Original | [x] VG state panels and controls |
| Settings | Index, profile, account, API/testing API, users/archived/integration, email, notifications, storage, e-signature, SMS, SSO, personalization, webhooks/events/secrets/HMAC, MCP | Partial VG | [x] Shared sections, forms, tables and navigation |
| Supporting views | Landing, newsletters, signature/initial edit, access-token reveal, PDF verification | Mixed | [x] Shared presentation |
| Static errors | 404, 422, 500 | Original standalone HTML | [x] Palette/font/layout consistent without application dependencies |

## Verification plan

- [x] Exact palette, semantic tokens, Inter WOFF2 headers/asset output and contrast.
- [x] Presentation-only diff; unchanged routes/controllers/models/API, document geometry and Vue script blocks.
- [x] Rails-aware ERB compilation, JavaScript/Vue parsing, lint and SCSS/Tailwind/Shakapacker builds.
- [x] `git diff --check` on presentation files and separately report pre-existing differences.
- [ ] Actual local browser: desktop/mobile dashboard, templates, editor, submissions, settings, login and signing screenshots.
- [ ] Available login/logout, navigation, filters/pagination, modal/drawer, editor and signing regressions. Do not fabricate records or sign real documents for testing.

Account-wide aggregate metrics/charts are not exposed by the dashboard controllers. Summaries must describe only already-loaded records on the current page, with no extra database queries or fabricated trend series. Native shell integration, licensing attribution, optional paid-feature placeholders and customer-provided document/logo content are retained.

Implementation checkboxes indicate source completion. Required authenticated browser/workflow checks remain pending; see [the delivery report](vg-ui-report.md).
