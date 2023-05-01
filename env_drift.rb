#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative "lib/env_parse"
require_relative "lib/env_audit"

def main(argv)
  files = argv.reject { |a| a.start_with?("--") }
  if files.length != 2
    warn "usage: ruby env_drift.rb BASE.env TARGET.env"
    return 2
  end
  base_entries, base_errors = EnvParse.parse(File.read(files[0]))
  target_entries, target_errors = EnvParse.parse(File.read(files[1]))
  findings = EnvAudit.audit(base_entries, target_entries, base_errors, target_errors)
  findings.each { |f| puts "#{f[:level].upcase} #{f[:code]} #{f[:key] || '-'} - #{f[:detail]}" }
  errors = findings.count { |f| f[:level] == "error" }
  puts "summary: #{errors} errors, #{findings.length - errors} warnings"
  errors > 0 ? 1 : 0
end

if __FILE__ == $PROGRAM_NAME
  exit(main(ARGV))
end
