# Changelog

All notable changes to bad-agent-kit are documented here, in Pi changelog
format (version headings match `package.json`).

## [Unreleased]

### Added

- GitHub Discussions enabled, seeded with a usage-feedback thread; README
  Feedback section now points there (issues for defects, discussions for
  stories), plus an explicit star ask — stars are the only identity-bearing
  usage signal; npm download counts are mostly CDN/mirror sync
- `scripts/npm-stats.sh`: deterministic usage stats (npm downloads + top days,
  GitHub traffic/cloners/referrers, repo signals, registry version drift) in
  one table

## [0.4.0] - 2026-11-28

### Fixed

- Removed dead orientation-sensor instructions pointing at the retired
  `~/code/.codex/hooks/` scripts from `bak` SKILL.md and the feature-work
  playbook — the repo's own lint/typecheck/test commands are now the stated
  baseline sensor
- pstack pin is now a verifiable git ref (cursor/plugins `9e278fe`, the commit
  that introduced pstack 0.15.48) instead of a floating version string;
  `check-upstream-paths.sh` verifies paths AT the pinned ref instead of HEAD
- Removed the nonexistent `go.uber.org/goleak/cmd/goleak` install target
  (goleak is a test dependency only)
- `.claude-plugin/plugin.json` version realigned with package.json (0.3.0)
- `detect-providers.sh`: manual-clone detection now prefers the plugin root
  (where `plugin.json` carries the version), records a `version` field as
  documented, and emits guaranteed-valid JSON via python3

### Changed

- CI action pins bumped to Node-24 majors (`actions/checkout@v7`,
  `actions/setup-node@v7`, node-version 24); README regained a CI badge and
  gained a Feedback section; emoji dropped from README, GLOSSARY, CHANGELOG
- README install block compressed to a loop; pstack clone URL corrected to a
  full repository spec; `adapters/pstack.md` link made clickable
- `providers.toml`: `setup` role added to both provider role lists (both
  providers declare setup skills in the manifest); builtin role vocabulary
  documented; all manifest `checked` dates refreshed to the 2026-11-28 audit
- `package.json` `files` now ships `CHANGELOG.md` and `.claude-plugin/` in the
  npm tarball
- `scrub.sh` patterns broadened (any `/home/<user>` literal, `aniqaqil06`,
  `@gmail`) and no longer self-embeds a personal path
- `CONTRIBUTING.md` no longer references the removed `bak-sync` loader;
  actual copy command documented
- `update.sh` now warns when `npx skills update` may drift an install off
  the pinned ref
- `bootstrap.sh` fails with a clear error when `--providers` is passed
  without a value

### Removed

- Codex-era placeholders from `bak` references: `$obsidian-vault`,
  unconditional `$openai-docs`, sandbox phrasing, `npx ctx7@latest` (now the
  installed `ctx7` CLI)
- `pstack:` / `mp:` / `(pstack)` attribution prefixes from the self-contained
  Go skills; duplicated rule blocks in go-plan/go-tdd/go-review now point at
  GO_RULES.md as the single source
- `babysit` `drive` mode ambiguity — the mode definition now states merging
  still requires explicit authority; `go-review` no longer claims
  self-containment while leaning on the router-owned review pipeline


## [0.3.0] - 2026-11-10

### Changed

- README slimmed to a consumer-first page; the full catalog table moved to
  `docs/catalog.md` (still shipped in the npm package); CI lockstep re-targeted
  to `docs/catalog.md` with no validator logic change
- Providers narrowed to the two workflow suites (mattpocock, pstack);
  vercel-labs and chrome-devtools removed from the provider model (standalone
  utilities, not SDLC suites)
- Contract made explicit and skills-agnostic: a suite plugs in via pin
  (`providers.toml`) + adapter (`adapters/*.md`) + detection
  (`detect-providers.sh`) — no router changes
- Removed pstack's phantom `mr` role and `pstack:babysit` route (builtin
  `babysit` is the only mr route); removed phantom `$ask-matt`
- Fixed `detect_mattpocock` operator-precedence bug (the canonical
  `~/.agents/skills` path was never honored)

### Removed

- vercel-labs and chrome-devtools provider pins, detection, install, and
  routing rows

## [0.2.0] - 2026-11-09

### Added

- Provider/adapter model: mattpocock, pstack, vercel-labs, chrome-devtools are
  OPTIONAL pinned providers (two-step proof: pin + on-disk detection)
- pstack as a first-class optional provider (plugin-channel only), including
  the manifest pins and data-only adapters (adapters/*.md)
- Phase contracts (plan/implement/review/mr) in bak/references/contracts.md
- Review pipeline (5 phases, SHA-bound exits) + MR babysitter loop
- Builtin `babysit` skill (gh + git, no external suite required)
- scripts/detect-providers.sh: two-step provider detection writing
  ~/.config/bak/providers.json (advisory only)
- Go lane de-wrappered: go-plan/go-tdd/go-review are fully self-contained
  (inline frontier interview / red-green-refactor / two-axis review);
  provider delegation is conditional, never load-bearing
- GO_RULES.md hardened with the 5 audited resources: Cheney perf workshop
  (P1-P8), Cheney never-start-a-goroutine (G1-G4), TDD lessons (T1-T5),
  Bloch API design (B1-B6), optional non-enforcing logging guidance (L1-L5)
- CI: upstream path-existence job (catches moved/deleted pins)

### Changed

- Fixed 6 stale mattpocock pins (grilling/migrate-to-shoehorn/scaffold-exercises
  moved; request-refactor-plan/resolving-merge-conflicts/qa removed upstream)
- Manifest upgraded to provider-grouped rows with channel, roles,
  required|optional, and checked date
- bootstrap.sh is detection-first; external suites install only via
  --providers flag; update.sh no longer runs blanket global updates
- Routing matrix is per-provider (mp:* / pstack:* / builtin) with the Go
  fence stated as an absolute invariant
- README: provider-layer diagrams, plan→implement→review→mr framing,
  per-provider install channels

## [0.1.2] - 2026-11-09

### Changed

- Stale-record sweep: routing matrix retitled BAK, legacy chief references
  removed from README catalog, GLOSSARY, SKILL.md descriptions
- Orchestrator: `bak-sync` / `bak-update` loader commands (repo is the source
  of truth; local copies re-localize on sync)

## [0.1.1] - 2026-11-09

### Changed

- Single public identity: BAK now expands to **Bad-Agent Kit** (native
  acronym); Batman remains theming only (tagline), never the name.

## [0.1.0] - 2026-11-09

### Added

- `bak` router skill (formerly chief): thin workspace router, portable core
- Curated skills catalog: README table in lockstep with `manifest/upstream-sources.txt`
- Go-first skill family: `go-plan` (grilling → to-spec), `go-tdd` (sensor gates
  + e2e outcome tests), `go-review` (two-axis + perf/race/security/solid lenses)
- `GO_RULES.md`: 24 sensor-tagged rules in HARD/REVIEW/EVIDENCE tiers
- Playbooks: feature-work, diagnosis, research-docs, go-work
- CI: privacy-scrub gate + catalog lockstep validation
- Bootstrap/update scripts; Claude Code plugin marketplace manifest; pi-package manifest
- Design evidence with `$HOME`-scrubbed provenance
