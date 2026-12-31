# Changelog

## [Unreleased]

## [0.12.0] - 2026-12-31

### Changed

- Development dependency updates (Playwright, markdownlint-cli2). No plugin
  code changes.

## [0.11.0] - 2026-12-26

### Added

- **The plugin's texts in Arabic, Simplified Chinese and Hindi.** Set `lang` to
  `ar`, `zh` or `hi`. The site's own `documents.labels` still win.

### Changed

- Sites and pages in these languages get translated texts instead of English ones.
- `_layouts/document.html` marks the date as left-to-right. Browsers turned it
  around after an Arabic word. Only sites with Arabic, Hebrew, Persian or Urdu
  need to update their copy of the template.

## [0.10.0] - 2026-12-25

### Added

- **The plugin's texts in Spanish, German and French.** Set `lang` to `es`, `de`
  or `fr`. The site's own `documents.labels` still win.

### Changed

- Sites and pages in these languages get translated texts instead of English ones.

## [0.9.0] - 2026-12-25

### Added

- **The texts of document pages, the category list, document search and icons in
  Danish and English.** They follow the page's `lang`, then the site's.
  `documents.labels` changes single texts or adds a language.
- Liquid filter `documents_text` for your own templates.

### Changed

- New runtime dependency: `jekyll-i18n-flow`.

### Upgrading

- The templates in a site's `_layouts` and `_includes` are copies that the plugin
  never updates. To get the translated ones, delete `_layouts/document.html`,
  `_includes/category_list.html` and `_includes/documents_search.html` if you
  haven't changed them; the next build copies them again.

## [0.8.0] - 2026-12-24

### Fixed

- Document pages are now written without any `collections` config. The
  generator created the `documents` collection before setting
  `output: true`, so Jekyll never wrote the pages unless the site
  configured the collection itself. Sites that relied on this can keep
  the pages off with `output: false` for `documents` under `collections`.
- `{% latest_documents %}` links now include the site `baseurl`, matching
  `doc_link` and `doc_category`. Remove any manual `baseurl` workaround
  around the tag.
- Icons, CSS and JavaScript provided by the site now take precedence over
  the packaged files at the same path instead of being overwritten.
- Client-side search now finds words that start or end with non-ASCII letters,
  such as "økonomi", "skilø", "übersicht" and "école". Lunr's ASCII-only
  trimmer stripped those letters from the index; it is replaced with a
  Unicode-aware one.
- Browser tests now serve the pinned Lunr URL from `node_modules` instead of
  falling through to the CDN.

### Changed

- Development Ruby pin bumped to 3.4.13 (CVE-2026-132825).
- Dev-tooling bumps: `rubocop` 1.92.2 → 1.93.0, `yard` 0.9.45 → 0.9.46,
  `markdownlint-cli2` 0.24.0 → 0.24.2, `@playwright/test`
  1.65.0 → 1.65.2; transitive bumps addressable 2.10.0,
  connection_pool 3.0.3, kramdown 2.6.1, parser 3.3.14.0, prism 2.1.0,
  public_suffix 7.1.0, regexp_parser 2.13.4, rubocop-ast 1.54.0,
  rubyzip 3.9.0, sass-embedded 1.108.2; `BUNDLED WITH` 4.0.24 → 4.1.2.
- CI: `ruby/setup-ruby` v1.338.0 → v1.345.0,
  `SonarSource/sonarqube-scan-action` v8.4.0 → v8.5.1,
  `softprops/action-gh-release` v3.0.4, `rubygems/release-gem` v1.5.0.
- Dependabot now covers npm dependencies.

### Removed

- The `braces` entry in `.audit-allow.json`: GHSA-vfj7-8cjw-p6xm was
  withdrawn, so the npm audit allowlist is now empty.

## [0.7.9] - 2026-11-10

### Added

- `rake docs:demo` — captures the checked-in illustrative overview as
  animated AVIF + WebP + static PNG (headless Chrome + ffmpeg + img2webp;
  build-host tools), embedded in README via `<picture>`. Examples are
  schematic, not generated from a live Jekyll build.

### Changed

- Gemspec `description` now renders as RDoc on rubygems.org — the heredoc
  opens with an `==`-level heading at column 0 so the gem page shows
  headings and bullet lists instead of one plain paragraph — and mentions
  the jekyll-imgflow-vscode VS Code companion extension for tag
  autocomplete.
- Dev-tooling bumps: `markdownlint-cli2` 0.24.0, `rubocop` 1.92.2,
  `@playwright/test` 1.65.0; transitive bumps addressable 2.9.2,
  csv 3.3.7, parser 3.3.13.0, sass-embedded 1.108.1, nokogiri 1.19.7,
  activesupport 8.1.4.1, minitest 6.1.0, irb 1.19.0;
  `BUNDLED WITH` 4.0.6 → 4.0.24.
- CI: `ruby/setup-ruby` pin bumped v1.335.0 → v1.338.0.
- CI: Semgrep runs as a pinned `semgrep/semgrep` container image
  (tag + sha256 digest), bumped to 1.183.0. Dependabot cannot update
  `jobs.<id>.container.image` refs (dependabot/dependabot-core#5819), so
  `dependabot.yml` documents the pin as a manual bump.
- CI: `SonarSource/sonarqube-scan-action` v8.3.0 → v8.4.0 (SHA pin).
- Spec cleanup: renamed the inverted "does not duplicate documents"
  generator example (it asserted documents ARE appended on a second
  `generate` run) and trimmed the `latest_documents` integration spec to
  the unique `Liquid::Template.parse` path it actually covers
  (319 examples).

### Security

- `markdownlint-cli2` 0.24.0 pulls in `markdownlint` → `re2js` 2.8.6,
  affected by GHSA-gg6h-894w-4m9c (quadratic-time DoS in lookbehind
  matching). Forced patched `re2js` ~2.8.7 (resolves to 2.8.8) via
  `overrides` — no allowlist entry needed.

## [0.7.8] - 2026-10-13

### Changed

- `rake quick` now runs `markdownlint` between RuboCop and RSpec (skipped when
  `node_modules` is absent), so the pre-push hook catches Markdown lint errors
  before CI instead of ~5 minutes in.
- `rake quality` runs `markdownlint` first, before the gem build/install, so
  trivial doc errors fail fast.
- CI workflow supports manual runs via `workflow_dispatch` (covers dropped
  push events).
- Bump dev dependencies: rubocop 1.92.0, @playwright/test 1.64.0 (plus
  transitive uri 1.1.2).

### Fixed

- `rake version:bump` now actually syncs `example/Gemfile.lock` — under
  `bundle exec`, `BUNDLE_GEMFILE` pinned the root Gemfile, so the `bundle
  lock` in `example/` silently rewrote the root lockfile instead — and
  regenerates `interface.yml`, which embeds the gem version and otherwise
  leaves `interface_spec` failing after every bump.

## [0.7.7] - 2026-10-06

### Added

- `Jekyll::Documents::Interface.to_h` — the public tag/filter/config/enum
  surface derived from the code constants and the Liquid tag registry,
  serialized to a committed `interface.yml` by `rake interface` for
  downstream tooling (e.g. the jekyll-imgflow-vscode parity spec).
- `spec/interface_spec.rb` pins code ↔ manifest ↔ docs: a stale
  `interface.yml`, an unmanifested tag/param/config key, or an
  undocumented tag/param fails the suite.
- README coverage for `document_icon alt:`, the `{% latest_documents %}`
  tag options (`count:`/`category:`), and `documents.include_extensions`.

### Security

- Dev-tooling audit gate: `scripts/npm-audit.mjs` + `.audit-allow.json`
  replace the bare `npm audit` CI step — patchable transitive deps are
  forced to fixed versions via `overrides` (smol-toml, katex), and only
  explicitly allowlisted unpatched advisories are tolerated (braces,
  dev-only, no patched release).

## [0.7.6] - 2026-09-29

### Added

- Optional document metadata and download-link attribute include hooks in the generated layout
- README recipe for provider-neutral template customization and optional GoatCounter click events

### Changed

- Bump dev dependencies: simplecov 1.3.1, @playwright/test 1.63.0, markdownlint-cli2 0.23.3 (plus transitive activesupport 8.1.4, regexp_parser 2.13.1, sass-embedded 1.105.0)

### Fixed

- Browser fixture build now invokes `bundle exec jekyll` and surfaces build output on failure — the previous bare `jekyll` invocation silently swallowed a sass-embedded version conflict

## [0.7.5] - 2026-09-21

### Changed

- Git hooks now live in `bin/hooks/` as tracked files — `bin/install-hooks.sh` sets `core.hooksPath` so git runs them directly, eliminating drift between committed and installed hooks
- `.ruby-version` is now the single source for the supported Ruby floor — the gemspec derives `required_ruby_version` from it instead of keeping a separate literal
- Bump `plaintext` to `~> 0.4`
- Sync `example/` lockfile with the root bundle (jekyll-documents 0.7.4, bigdecimal 4.1.3, google-protobuf 4.36.2, sass-embedded 1.104.1)

### Fixed

- `.devin/wiki.json` steering notes updated to `Ruby >= 3.4` and the stale RSpec example count removed (matched the gemspec requirement and current gates)
- Added `rake version:check_consistency` (wired into `version:pre_release`) — fails the release if `Ruby >= X.Y` literals in tracked docs or `.rubocop.yml`'s `TargetRubyVersion` don't match the `.ruby-version` floor

## [0.7.4] - 2026-09-18

### Added

- Added Codecov coverage reporting: CI uploads Cobertura XML (via `simplecov-cobertura`) after the Ruby quality suite, with `codecov.yml` status checks (98% project / 90% patch targets)

### Changed

- Auto-update `Gemfile.lock` on `rake version:bump` via `bundle lock` (use `SKIP_LOCK=1` to skip)
- Further reduced `latest_documents.rb` `render` complexity by extracting `resolve_count` and `select_documents`
- Extracted shared `TagHelpers` module (markup parsing, document collection access, path normalization, HTML escaping) used by `doc_link`, `doc_category`, `document_icon`, and `latest_documents` tags — removes SonarCloud-flagged duplication
- Extracted shared `liquid tag helpers` spec context (`spec/support/shared_context_tags.rb`) for tag spec setup
- Added `.sonarcloud.properties` excluding `spec/fixtures/` from SonarCloud duplication analysis (fixture templates intentionally mirror shipped includes/layouts)

## [0.7.3] - 2026-09-10

### Added

- Added Semgrep CE security scanning with a custom ReDoS detection rule for pre-commit and CI
- Added CodeFactor code quality analysis badge and integration
- Added SEMGREP_APP_TOKEN integration for Cloud dashboard sync from CI
- Added `rake version:pre_release` task for pre-release security gate with FORCE=1 override

### Changed

- Updated CI to Node.js 26 and current Node 24-based GitHub Actions runtimes
- Pinned all GitHub Actions to commit SHAs to prevent supply-chain attacks
- Added cooldown period to Dependabot configuration
- Pinned Lunr.js CDN to version 2.3.9 with SRI integrity hash
- Bumped actions/checkout to v7.0.1 (SHA-pinned)
- Reduced method complexity across 6 flagged CodeFactor findings:
  - `generator.rb`: Extracted `process_file` and `merge_passthrough_fields` from `generate` and `configure_client_search`
  - `doc_link.rb`: Extracted `match_documents` and `report_ambiguous` from `find_document`
  - `doc_category.rb`: Extracted `match_categories` and `report_ambiguous_category` from `resolve_category`
  - `latest_documents.rb`: Extracted `render_list` and `list_item` from `render`
  - `options_parser.rb`: Extracted `read_value` from `parse_options`

### Fixed

- Replaced dangerous subshell in system spec with Open3.capture2

## [0.7.2] - 2026-09-09

### Fixed

- Replaced polynomial-time Liquid tag option regexes with a shared linear-time parser

## [0.7.1] - 2026-09-09

### Changed

- Development dependencies now live in `Gemfile`; the gemspec declares runtime dependencies only
- Removed redundant transitive dependency pins and made `Gemfile` read the exact Ruby version from `.ruby-version`
- Refreshed compatible locked dependency versions and tracked `Gemfile.lock` for reproducible CI development environments
- Updated CI and release workflows to use `.ruby-version`

## [0.7.0] - 2026-09-05

### Added

- Added stable `source_path`, `category_path`, and `category_slug` document metadata and JSON index fields
- Added exact `path:` resolution for document and category tags plus explicit category aggregation
- Added path/date permalink placeholders and full-path-first category mappings
- Added configurable `warn` or `strict` handling for unresolved and ambiguous tag references

### Fixed

- Ambiguous tags no longer silently select the first match
- Duplicate generated permalinks now abort the build and identify every conflicting source file

## [0.6.1] - 2026-09-03

### Changed

- Text extraction cache keys now include the source digest, extraction configuration, Plaintext version, and cache schema version so configuration or extractor changes invalidate stale results
- Extracted document content now retains searchable metadata for title, category, file type, and date
- Text cache cleanup now preserves shared digest files and removes orphaned files safely
- Text extraction now enforces `text_max_bytes` as a UTF-8 byte limit and closes source files after reading
- PDF extraction now discovers `pdftotext` from `PATH`; added macOS and Debian/Ubuntu setup instructions and CI coverage with `poppler-utils`
- Configured text cache directories are excluded from Jekyll output regardless of the `extract_text` setting
- Rake packaging and test tasks no longer perform duplicate work and install only the current package artifact
- Removed redundant package metadata and duplicate development dependency declarations

### Fixed

- Replaced use of the private ActiveSupport deprecation API with the public `ActiveSupport.deprecator` API
- Empty extraction results now fall back to metadata-only searchable content
- Manifest loading now validates entries, logs filesystem read failures, and resets dirty state after successful saves
- Updated stale CI, development, cache-cleanup, and package-lock documentation

### Tests

- Added real PDF extraction coverage and stronger cache-hit/persistence assertions
- Added tests for cache configuration invalidation, UTF-8 byte truncation, shared cache references, orphan cleanup, and conditional cache exclusion

## [0.6.0] - 2026-08-27

### Added

- Auto-inject `file_type`, `icon_url`, and `icon_set` into jekyll-client-search's `passthrough_fields` config when `documents` is in the search collections — zero extra config needed for icons in search results
- Documented field renaming in jekyll-client-search for integration with other search conventions
- Framework-agnostic CSS file (`assets/css/documents.css`) with icon scaling utility classes (`icon-x1` through `icon-x9`: 16px to 512px) — no dependency on Bulma, Bootstrap, or Tailwind
- Icons default to `1em` (line-height) so they scale with surrounding text

### Changed

- Renamed icon CSS class from `file-icon` to `document-file-icon` to avoid collision with Bulma's `.file-icon` (which uses `display: flex` and breaks inline SVG icons onto a separate line)
- Inline `1em` sizing added to JS-rendered and folder icons as a fallback when the CSS file is not included

## [0.5.0] - 2026-08-27

### Added

- Text extraction from PDF, DOCX, XLSX, PPTX, ODT, ODS, and ODP files via the optional `plaintext` gem, enabling full-text search of document contents through `jekyll-client-search`
- `extract_text` configuration option to enable text extraction (disabled by default)
- `text_max_bytes` configuration option to control extracted text truncation (default 500KB)
- `text_cache_dir` configuration option for the persistent cache directory (default `.cache/jekyll-documents`)
- `TextExtractionManifest` class with SHA-256 content-based cache invalidation, atomic writes, sharded text file storage, and automatic cleanup of entries for deleted source files
- Cache directory excluded from Jekyll build output via a `:site, :after_init` hook
- 9 integration tests with real DOCX and ODT fixtures validating extraction, caching, manifest persistence, and cleanup
- `plaintext` as a development dependency for testing extraction

### Changed

- Minimum Ruby version raised from 3.3 to 3.4 (tested on Ruby 3.4.10)
- RuboCop target version updated from 3.3 to 3.4
- Updated development dependencies: `rubocop` ~> 1.90, `rubocop-performance` ~> 1.27, `simplecov` ~> 1.1, `rake` ~> 13.4
- Updated Gemfile pins: `google-protobuf` ~> 4.36, `sass-embedded` ~> 1.103
- CI workflow matrix simplified to Ruby 3.4 only (dropped 3.3)
- `documentation_uri` in gemspec metadata now points to DeepWiki instead of duplicating the GitHub repo URL
- Removed redundant `homepage_uri` from gemspec metadata (already covered by `spec.homepage`)
- Suppressed ActiveSupport deprecation warnings from the `plaintext` gem (`String#mb_chars`, deprecated in Rails 8.2)

### Fixed

- `CHANGELOG.md` file permissions corrected to be world-readable (was `600`, now `644`)

## [0.4.0] - 2026-08-26

### Added

- `categories` array baked into each document's data (in addition to the existing singular `category`) for compatibility with search plugins like `jekyll-client-search` that expect the plural Jekyll convention
- Searchable content string (title, category, file type, date) set as document content so client-side search engines can index uploaded documents

### Changed

- Refactored `Generator#generate` by extracting `bake_document_data` and `searchable_content` helper methods to keep method length within RuboCop limits
- Simplified release workflow to tag-push trigger (`push: tags: v*`) — no manual `gh release create` needed
- Switched to RubyGems trusted publishing (`rubygems/release-gem@v1` with OIDC)
- Centralized version in `version.rb` as single source of truth — removed `version` field from `package.json` (was drifted to 0.3.1)
- Added `rake version:bump` and `rake version:check_changelog` tasks
- Added CHANGELOG gate to release workflow (fails if entry missing for the version)
- Added `npm audit` and `npm outdated` (non-blocking) to CI
- Replaced `setup_hooks.sh` with `bin/install-hooks.sh` (pre-commit: rubocop only, pre-push: rubocop + rspec)
- Dropped reek from gemspec, Rakefile, and deleted `.reek.yml` (KISS)
- Deleted `bump_version.sh`, `release.sh`, `rollback.sh` — replaced by rake tasks and release workflow
- Renamed `AI_INSTRUCTIONS.md` to `AGENTS.md` (agents.md open convention)
- Updated `CLAUDE.md` and `.windsurfrules` to point to `AGENTS.md`

## [0.3.3] - 2026-08-12

### Added

- `{% doc_link "title" %}` Liquid tag for linking to documents by partial title or slug match (case-insensitive); renders file icon, title, and human-readable file size; supports `text:"custom label"`, `icon:false`, and `size:false` options
- `{% doc_category "name" %}` Liquid tag for linking to category pages or listing documents by category; supports `text:"label"`, `list:true`, and `limit:N` options
- `file_size` attribute baked into each document's data at generation time
- `file_url` and `file_size` fields included in the generated `/documents.json` index
- 30 RSpec examples covering `DocLinkTag` and `DocCategoryTag` (exact/partial matching, slug matching, icon/size rendering, custom text, baseurl, HTML escaping, list mode, limit, sorting, empty collection handling)

## [0.3.2] - 2026-08-12

### Added

- Auto-registration of gem-packaged `_layouts` and `_includes` via a `:site, :after_init` hook so Jekyll discovers the `document` layout and all includes without the gem being declared as a theme; user-provided files always take precedence
- 7 RSpec examples for `LayoutRegistrar` covering copy, override, idempotency, and hook registration

### Fixed

- Corrected publish workflow Ruby version from 3.2 to 3.3 to match the gemspec `required_ruby_version` so the gem builds and publishes to RubyGems successfully

## [0.3.1] - 2026-08-03

### Added

- Added the context-aware `{% document_icon page %}` Liquid tag for simple icon rendering
- Added installed-gem system coverage for all supported document types and icon themes
- Added Playwright browser coverage for search interaction, links, icons, baseurl, and network errors

### Changed

- Minimum Ruby version raised from `>= 3.2` to `>= 3.3`
- Updated RuboCop target Ruby version to 3.3
- Updated compatible development gems, including RuboCop, Reek, RSpec, and Playwright tooling
- Test and quality tasks now rebuild and force-install the gem before testing
- Added package-content checks to verify the built gem contains runtime templates, icons, JavaScript, and Liquid tags

### Fixed

- Corrected non-color icon mappings to reference packaged SVG assets
- Registered packaged icons and search JavaScript for copying during Jekyll builds
- Made document search respect the configured index path and site base URL
- Hardened document search index validation and disabled the search include when JSON indexing is disabled
- Escaped search-result URLs, icon URLs, titles, categories, and dates before rendering
- Added the missing date conversion required for Jekyll 4.4 document publishing
- Removed duplicate search scripts from the example site
- Made Reek failures fail the quality task consistently

### Verification

- 186 Ruby/system examples passing with 100% Ruby line coverage
- 3 Playwright browser tests passing
- 0 RuboCop offenses, 0 Reek warnings, and 0 Bundler Audit vulnerabilities

## [0.3.0] - 2026-07-23

### Added

- **Baked icon data**: Generator now bakes `icon_url` and `icon_set` into each document's data at build time, eliminating the need for Liquid context in filters
- **`FileTypeIcons.icon_for` class method**: Allows icon URL resolution without a Liquid context (used by generator)
- **Search JavaScript wired up**: `_includes/documents_search.html` now loads Lunr.js and `documents-search.js` for out-of-the-box client-side search
- **jekyll-sitemap integration**: `TextStaticFile` exposes `sitemap: false` data to exclude generated JSON index from sitemap
- **Unit tests for `FileTypeIcons.icon_for`**: 5 new tests covering all icon sets, fallbacks, and nil handling
- **Generator tests for icon data**: Tests verifying `icon_url` and `icon_set` are correctly baked into document data
- **System test for full build pipeline**: End-to-end test covering generator → JSON index → tag rendering

### Changed

- **Minimum Ruby version**: Bumped from `>= 2.7` to `>= 3.2` (zeitwerk 2.7+ — a Jekyll dependency — requires Ruby >= 3.2)
- **RuboCop `TargetRubyVersion`**: Updated from `2.7` to `3.2` to match gemspec
- **Templates use baked icon data**: `latest_documents.html`, `documents_list.html`, `document.html` now use `{{ doc.icon_url }}` instead of the broken `file_type_icon_tag` filter
- **`category_list.html` icon set**: Now reads `icon_set` from first document's baked data instead of non-functional `site.documents.icon_set`
- **`latest_documents.html` count fallback**: Simplified to `| default: 5` since `site.config` is inaccessible in Liquid
- **Reek configuration**: Updated `.reek.yml` with targeted exclusions for design-inherent warnings
- **Code quality**: Renamed uncommunicative variables (`s` → `slug`/`result`, `d` → `doc`, `m` → `match`, `y/m/d` → `year/month/day`) across all source files
- **Reduced duplicate method calls**: Extracted `data = doc.data` locals in generator, JSON index generator, and latest documents tag
- **Simplified `get_icon_set`**: Reduced from 6 statements to 3 using safe navigation with `dig`
- **Test suite**: 167 examples (up from 79), 100% line coverage (212/212 lines)
- **RuboCop**: 0 offenses (24 files inspected)
- **Reek**: 0 warnings (7 files inspected)

### Fixed

- **Icon set config ignored in templates** (High): `file_type_icon_tag` filter never received Liquid context, causing `icon_set` config to be silently ignored — always fell back to `"color"`. Fixed by baking icon URLs into document data at generation time
- **`rel_path` slicing** (Low): Replaced fragile `path[(site.source.length + 1)..]` with `String#delete_prefix` for robustness
- **`Date.parse` in `parse_filename`** (Low): Replaced with `Date.new(year, month, day)` using integer-converted regex captures for clarity
- **`category_list.html` folder icon** (Low): `site.documents.icon_set` always resolved to `nil` since `site.documents` is an array — now reads from baked document data
- **Search include missing JavaScript** (Medium): `documents_search.html` had input/results elements but no script tags — now loads Lunr.js and search JS
- **No active jekyll-sitemap integration** (Low): JSON index file now flagged with `sitemap: false` to exclude it from sitemap

## [0.2.0] - 2026-03-12

### Added

- **Comprehensive code quality tools** (RuboCop, Reek, Bundler Audit, SimpleCov)
- **98.99% test coverage** with integration tests for Liquid tags
- **Enhanced release automation** with 10 safety checks and validations
- **Pre-commit hooks** for automatic quality checks
- **Dry-run mode** for release preview
- **Rollback capability** for undoing releases
- **Automated CHANGELOG templates** when bumping versions
- **Release notes generator** with clipboard integration
- **Git status and dependency checks** before release
- **Version consistency validation** across files
- **Post-release verification** with helpful links

### Changed

- **Consolidated documentation** (README.Development.md combines all dev docs)
- **Simplified README.md** with KISS approach
- **Improved Rake tasks** with better organization and help system
- **Enhanced test suite** with 79 passing tests
- **Better error handling** in release scripts

### Fixed

- **Liquid tag testing** through integration tests (resolves 98% coverage)
- **Keyword argument compatibility** in filters
- **Release script safety** with comprehensive validation
- **Documentation consistency** across all markdown files

### Development

- **Quality metrics**: 98.99% coverage • 0 vulnerabilities • 3 RuboCop offenses
- **Release workflow**: Fully automated with rollback capability
- **Testing**: 79 examples, 0 failures, integration tests for all features

## [0.1.2] - 2026-03-09

### Added

- **Release automation scripts**

## [0.1.1] - 2026-03-09

### Added

- **4 icon sets**: color, lines, minimal, ultra-minimal (configurable)
- File type icons for 20+ formats (PDF, DOCX, XLSX, etc.)
- Folder icons for category lists
- Icons in all views: document pages, lists, search results, categories
- `file_type_icon` and `file_type_icon_tag` Liquid filters
- RSpec test suite (100+ tests, all passing)
- YARD documentation
- Example Jekyll site
- CI/CD workflow (GitHub Actions)
- `icon_set` configuration option

### Fixed

- Icon URLs (now using actual svgrepo.com icons)
- XSS vulnerabilities (HTML escaping)
- Date format standardized to ISO (YYYY-MM-DD)
- Slug generation edge cases
- JavaScript search null safety

### Changed

- Icons now included in gem (no external dependencies)
- JSON index includes file_type and extension
- Search results display icons dynamically
- Improved documentation and examples

### Attribution

- Icons from [SVG Repo](https://www.svgrepo.com)

## [0.1.0] - 2026-03-09

### Initial Release

- Auto-collection from `assets/documents/`
- Filename parsing: `YYYY-MM-DD_Title.ext`
- Category from folder structure
- Strict validation (configurable)
- JSON index for Lunr search
- Theme assets (layouts, includes, JS)
- Sitemap compatible
