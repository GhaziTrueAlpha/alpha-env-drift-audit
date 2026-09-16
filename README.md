# Dotenv Drift & Secret Auditor

> Deployments fail when production .env files drift from the baseline contract or keep placeholders, empty values, and weak secrets. This Ruby 3 CLI parses dotenv syntax, compares target files against a baseline, and reports missing, extra, duplicate, and unsafe values without ever printing raw secret values.

**Stack:** Ruby

**Status:** v0.16.0 development checkpoint (2026-09-16)

## Recent checkpoints
- v0.11.0 (2024-08-29): clarify Add starter tests for dotenv parsing and structural drift findings implementation notes in DEVLOG
- v0.12.0 (2025-08-16): Add starter tests for dotenv parsing and structural drift findings
- v0.13.0 (2025-08-18): expand Harden dotenv parser for export, quotes, and invalid key names implementation notes in DEVLOG
- v0.14.0 (2026-01-18): Harden dotenv parser for export, quotes, and invalid key names
- v0.15.0 (2026-09-14): Add JSON output, strict mode, and option validation to env CLI
- v0.16.0 (2026-09-16): review Add dotenv edge-case fixture with quotes, exports, and reused values implementation notes in DEVLOG

## Next milestone
- v0.17.0: Add dotenv edge-case fixture with quotes, exports, and reused values
