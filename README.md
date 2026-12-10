# Dotenv Drift & Secret Auditor

Deployments fail when production .env files drift from the baseline contract or keep placeholders, empty values, and weak secrets. This Ruby 3 CLI parses dotenv syntax, compares target files against a baseline, and reports missing, extra, duplicate, and unsafe values without ever printing raw secret values.

**Stack:** Ruby  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Parses export prefixes, quoted values, comments, and malformed dotenv lines
- Detects missing baseline keys, extra keys, duplicates, placeholders, and empty values
- Flags weak secrets, single-class secrets, and secrets reused across keys while redacting values
- Emits text or JSON reports with strict mode for CI gates

## Quick start
```bash
Run ruby env_drift.rb samples/base.env samples/prod.env, adding --json for machine-readable output and --strict to fail on warnings. Run the test suite with ruby test/env_drift_test.rb.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `env_drift.rb`
- `lib/env_audit.rb`
- `lib/env_parse.rb`
- `samples/base.env`
- `samples/edge.env`
- `samples/prod.env`
- `test/env_drift_test.rb`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
