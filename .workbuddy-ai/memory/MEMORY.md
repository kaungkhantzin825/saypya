# LearningWeb — Project Memory

Laravel 10 LMS, "Sanpya Online Academy" (sanpyalearning.com). Dev on Windows
`d:\education\LearningWeb`; prod Linux `/var/www/html/sanpyalearning`.

**Read the canonical sources first. This file is only a short index of *state, environment traps and
domain rules those guides don't state*:**

| Source | Covers |
|---|---|
| `CLAUDE.md` | backend, deploy sequence, roles/Kernel, domain model, FK rules, auth/registration flow |
| `FRONTEND_GUIDE.md` | Inertia/Vue architecture, Tailwind + Myanmar typography rules, `DataTable`/`AppImage`/`PageHero`, admin conventions, server-side contracts |
| `.workbuddy-ai/memory/TESTING.md` | Playwright toolbox + harness lessons |
| `.workbuddy-ai/memory/SANPYA_APP.md` | `sanpya_app/` Flutter mobile client |

Do not duplicate guide content here.

| Surface | Stack | Status |
|---|---|---|
| public site + student area | Inertia v2 + Vue 3 + TS + Tailwind (shadcn-style) | done |
| `admin` panel | same Vue stack | 2 Blade pages left |
| `instructor` panel | Blade + AdminLTE 3 + Alpine | untouched (12 pages) |
| `sanpya_app/` | Flutter 3.38 + Dart 3.12 | student-only — see SANPYA_APP.md |

## Migration state (started 2026-10-01)

Migrated to Vue: `layouts/AdminLayout.vue` (role-aware, shared by both panels),
`components/ui/{DataTable,ImageUpload,AppImage}.vue`, `components/charts/{LineChart,DoughnutChart}.vue`
(hand-rolled SVG — **no Chart.js**), and all `pages/Admin/*` except `users/{show,create-lecturer}`.
`lib/routes.ts` is hand-written (no Ziggy). Admin Blade went 48 → 2. `app.blade.php` is the Inertia
root — never delete.

**Migration loop (proven, non-negotiable):** controller → `Inertia::render` → build page →
`vue-tsc --noEmit` → **non-destructive** rebuild (`.workbuddy-ai/build-safe.mjs`) → E2E with a throwaway
fixture → **only then** back up (`.workbuddy-ai/backup/blade-views-<date>/` + SHA-256 manifest) +
delete the orphaned Blade view.

## Environment traps

- **Local MySQL must be running.** XAMPP's MariaDB isn't a Windows service and `sc.exe` is blacklisted:
  `/c/xampp/mysql/bin/mysqld.exe --defaults-file="C:/xampp/mysql/bin/my.ini" --standalone`.
  `[2002] connection refused` means MySQL is down, not a broken app. It also dies silently *mid-run* —
  re-check the port before blaming a code change. The app's own DSN uses `127.0.0.1` + user `sammy`,
  so a passing `mysql.exe -u root` probe does **not** prove the app can connect.
- **MySQL CLI needs `--default-character-set=utf8mb4`** or Myanmar returns `?`. It emits CRLF, so
  `split('\n')` leaves a stray `\r` — enough to break `WHERE key = 'x\r'`.
- **`public/hot` is legitimate iff a Vite dev server really runs.** With one running the browser loads
  *source* modules (so `npm run build` changes nothing the tests see); without it the browser serves
  **built** assets, so a source edit needs a rebuild first.
- **Vite's clean step can hit `SAFE_DELETE_BULK_CONFIRM_REQUIRED`** — don't split deletes to work around
  it; use `.workbuddy-ai/build-safe.mjs` (`emptyOutDir:false`, keeps old hashed assets, updates manifest).
- **Laravel's Vite plugin full-reloads on `.blade.php`/asset change**, aborting an in-flight `page.goto`
  with `net::ERR_ABORTED` — never edit `resources/` mid-run.
- **`artisan serve` does not work here** — its child PHP process never binds the port. Use
  `php -S 127.0.0.1:8123 -t public public/index.php` with `run_in_background: true`.
- **Bash kills commands at 120s** — long suites need `run_in_background: true`.
- **A half-finished merge may exist.** `<<<<<<<` in `routes/web.php` is a ParseError that kills the app.
  Check `grep -rn '^<<<<<<<' routes/ app/` and `ls .git/MERGE_HEAD`. `routes/web.php` was git-`UU`;
  `package-lock.json` has 24 conflict blocks (runtime-irrelevant).

## ⚠️ Two copies of this project exist on disk

`D:\education\LearningWeb` (**this workspace / migrated**) vs `D:\Education Web\LearningWeb` (older,
**still Blade**). Names differ only by a space and case. If the user says "it's still Blade", first
check which directory `php artisan serve` runs from. Fingerprint:
`curl -s <url>/build/manifest.json | wc -c` → ~53 KB = migrated, ~255 B = old.

**DB credentials:** this workspace's `.env` is `DB_DATABASE=sanpyayeee`, `DB_USERNAME=sammy`,
`DB_HOST=127.0.0.1`. (An older note claimed `Learningweb` — that was wrong.) **The local XAMPP MariaDB
rejects that user**: the app fails with `SQLSTATE[HY000] [1045] Access denied for user
'sammy'@'localhost'`, so *any* DB-backed page/endpoint 500s locally even though MySQL is up. The DB is
only *apparently* fine — `mysql.exe -u root` succeeds while the app's own connection fails. Endpoints
that never touch the DB (e.g. `POST /api/register/verify` reading the file cache) still work.

## Domain rules the guides don't state

- **Web ⇄ mobile API must stay in lockstep.** `routes/api.php` + `app/Http/Controllers/Api/*` mirror the
  web flows; when a web flow changes, check the API. The API registration now mirrors the web
  (`register` → cache-parked signup + emailed 6-digit code → `register/verify` creates the user
  `active` + returns a Sanctum token), and `GET /api/app-config` exposes `registration_enabled` so the
  app can hide Sign Up. Media URLs in API payloads must be built with request-aware `asset()`, never a
  hardcoded `https://sanpyalearning.com/`.
- **Never derive page statistics from a paginator** — `$paginator->count()` only sees the current page.
  Run a separate aggregate.
- **Aggregate aliases must not collide with `$casts`** — `selectRaw('SUM(passed = 1) as passed')` on
  `ExamAttempt` returns a *boolean*. Alias to `passed_count`.
- **`required_if:x,v|array|min:2` is a trap** — `required_if` only drops the *required* check, so `min:2`
  still fails a present-but-empty array. Use `exclude_unless:x,v|required|array|min:2`.
- **Whitelist any column name interpolated into `orderBy()`** (`usersIndex`/`coursesIndex` do).
- **`sortByDesc(...)->take(...)` yields non-sequential keys**, so JSON serialises it as an object, not an
  array. `->values()` is load-bearing.
- **`User` uses `SoftDeletes`** (delete = `deleted_at`); `Course`, `Category`, `Review`,
  `ContactMessage`, `BlogPost`, `HeroSlide`, `Exam` do **not**.
- **Unique constraints that break fixtures:** `reviews` and `enrollments` both have
  `UNIQUE (user_id, course_id)`; `blog_posts.slug` is unique. `enrollments.enrolled_at` is
  `ON UPDATE CURRENT_TIMESTAMP` — approving an enrollment resets it and breaks date filters.
- **Two key/value stores:** `Setting` (`settings` table, feature flags e.g. `registration_enabled`) and
  `SiteSetting` (`site_settings`, typed/grouped/labelled, admin-editable). Both cache 1h under
  `setting_{key}` and forget on write. Use `SiteSetting` for Settings-page items.
- **`courses` has no `is_published`** — it is `status='published'` (`Course::scopePublished`). Exams *do*
  have `is_published`.
- **A contentless hero slide must never reach the DOM.** The homepage hero is full-bleed (`Home.vue`):
  the active slide's photo is an absolutely positioned `object-cover` background under a themed gradient
  scrim, and the dotted `hero-backdrop` texture renders only when there is no photo. `hero_slides.image`
  is **NOT NULL**, so it cannot detect an empty slide — the carousel instead drops any slide whose title
  *and* subtitle are unusable, where `usableText()` counts punctuation-only values (`-`, `—`, `N/A`) as
  empty. `.fade-*` classes live in `inertia.css`.
- **Pre-existing missing views (unresolved):** `DiscussionController::index`/`show` reference
  `courses.discussions.*`; instructor exam `grade`/`results` are missing too.
- `tests/` holds only stock examples — effectively no coverage; verify by hand.

## Verification

**→ Read `.workbuddy-ai/memory/TESTING.md` before writing or running any Playwright suite.** It holds the
toolbox paths, the harness lessons that cost real time (stale `data-page`, Inertia login polling, SVG
`innerText`, `ERR_NETWORK_IO_SUSPENDED`, geometry-not-presence) and the suite inventory.

- **Bash kills commands at 120s** — long suites need `run_in_background: true`.
- **Re-run the regression suites after any layout-wide nav change.**
