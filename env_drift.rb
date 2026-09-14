#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require_relative "lib/env_parse"
require_relative "lib/env_audit"

def format_finding(f)
  loc = f[:line] ? "line #{f[:line]}" : "baseline"
  "#{f[:level].upcase} #{f[:code]} #{f[:key] || '-'} (#{loc}) - #{f[:detail]}"
end

def summarize(findings)
  errors = findings.count { |f| f[:level] == "error" }
  { errors: errors, warnings: findings.length - errors, total: findings.length }
end

def main(argv)
  json = argv.include?("--json")
  strict = argv.include?("--strict")
  unknown = argv.select { |a| a.start_with?("--") && !%w[--strict --json].include?(a) }
  files = argv.reject { |a| a.start_with?("--") }
  if unknown.any? || files.length != 2
    warn "usage: ruby env_drift.rb BASE.env TARGET.env [--strict] [--json]"
    return 2
  end
  files.each do |f|
    unless File.file?(f)
      warn "error: file not found: #{f}"
      return 2
    end
  end
  base_entries, base_errors = EnvParse.parse(File.read(files[0]))
  target_entries, target_errors = EnvParse.parse(File.read(files[1]))
  findings = EnvAudit.audit(base_entries, target_entries, base_errors, target_errors)
  summary = summarize(findings)
  if json
    puts JSON.pretty_generate({ baseline: files[0], target: files[1], summary: summary, findings: findings })
  else
    findings.each { |f| puts format_finding(f) }
    puts "summary: #{summary[:errors]} errors, #{summary[:warnings]} warnings"
  end
  return 1 if summary[:errors] > 0 || (strict && summary[:warnings] > 0)
  0
end

if __FILE__ == $PROGRAM_NAME
  exit(main(ARGV))
end
