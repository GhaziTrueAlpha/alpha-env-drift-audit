# Dotenv Drift & Secret Auditor

> Deployments fail when production .env files drift from the baseline contract or keep placeholders, empty values, and weak secrets. This Ruby 3 CLI parses dotenv syntax, compares target files against a baseline, and reports missing, extra, duplicate, and unsafe values without ever printing raw secret values.

**Stack:** Ruby

**Status:** v0.6.0 development checkpoint (2023-01-28)

## Recent checkpoints
- v0.1.0 (2019-12-07): Create dotenv parser library with line numbers and syntax errors
- v0.2.0 (2019-12-19): capture Add baseline environment contract sample for billing service implementation notes in DEVLOG
- v0.3.0 (2021-02-25): Add baseline environment contract sample for billing service
- v0.4.0 (2021-02-27): record Add drifted production env sample with empty and short secrets implementation notes in DEVLOG
- v0.5.0 (2023-01-23): Add drifted production env sample with empty and short secrets
- v0.6.0 (2023-01-28): outline Add structural drift audit for missing, extra, and duplicate keys implementation notes in DEVLOG

## Next milestone
- v0.7.0: Add structural drift audit for missing, extra, and duplicate keys
