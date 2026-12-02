# Dotenv Drift & Secret Auditor

> Deployments fail when production .env files drift from the baseline contract or keep placeholders, empty values, and weak secrets. This Ruby 3 CLI parses dotenv syntax, compares target files against a baseline, and reports missing, extra, duplicate, and unsafe values without ever printing raw secret values.

**Stack:** Ruby

**Status:** v0.21.0 development checkpoint (2026-12-02)

## Recent checkpoints
- v0.16.0 (2026-09-16): review Add dotenv edge-case fixture with quotes, exports, and reused values implementation notes in DEVLOG
- v0.17.0 (2026-10-11): Add dotenv edge-case fixture with quotes, exports, and reused values
- v0.18.0 (2026-10-23): refine Add expanded env audit tests for secret variety, redaction, and fixtures implementation notes in DEVLOG
- v0.19.0 (2026-11-18): Add expanded env audit tests for secret variety, redaction, and fixtures
- v0.20.0 (2026-11-21): record Detect reused secrets, sort missing keys last, and finalize env checks implementation notes in DEVLOG
- v0.21.0 (2026-12-02): tighten Detect reused secrets, sort missing keys last, and finalize env checks implementation notes in DEVLOG

## Next milestone
- v1.0.0: Detect reused secrets, sort missing keys last, and finalize env checks
