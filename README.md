# Dotenv Drift & Secret Auditor

> Deployments fail when production .env files drift from the baseline contract or keep placeholders, empty values, and weak secrets. This Ruby 3 CLI parses dotenv syntax, compares target files against a baseline, and reports missing, extra, duplicate, and unsafe values without ever printing raw secret values.

**Stack:** Ruby

**Status:** v0.11.0 development checkpoint (2024-08-29)

## Recent checkpoints
- v0.6.0 (2023-01-28): outline Add structural drift audit for missing, extra, and duplicate keys implementation notes in DEVLOG
- v0.7.0 (2023-02-21): Add structural drift audit for missing, extra, and duplicate keys
- v0.8.0 (2023-03-02): clarify Add CLI entry point combining parser and drift audit output implementation notes in DEVLOG
- v0.9.0 (2023-05-01): Add CLI entry point combining parser and drift audit output
- v0.10.0 (2024-08-21): Add value safety checks for placeholders, weak secrets, and redaction
- v0.11.0 (2024-08-29): clarify Add starter tests for dotenv parsing and structural drift findings implementation notes in DEVLOG

## Next milestone
- v0.12.0: Add starter tests for dotenv parsing and structural drift findings
