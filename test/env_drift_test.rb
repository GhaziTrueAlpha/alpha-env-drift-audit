require_relative "../lib/env_parse"
require_relative "../lib/env_audit"

def check(cond, label)
  raise "FAIL: #{label}" unless cond
end

pair = ->(text) { EnvParse.parse(text) }
count = 0

base = <<~ENV
  APP_ENV=production
  DATABASE_URL=postgres://base/db
  STRIPE_SECRET=replace-me
  MAX_UPLOAD_MB=25
ENV
clean, clean_err = pair.call(base)
check(clean.length == 4 && clean_err.empty?, "parse clean baseline")
count += 1
check(EnvAudit.audit(clean, clean).empty?, "identical env has no findings")
count += 1

errors, errs = pair.call("NOT A VALID LINE\n")
check(errors.empty? && errs.length == 1 && errs[0][:code] == "syntax", "syntax error captured")
count += 1
badkey, badkey_err = pair.call("9BAD=value\n")
check(badkey.empty? && badkey_err[0][:code] == "bad_key", "bad key rejected")
count += 1

target = <<~ENV
  export APP_ENV="production"
  DATABASE_URL='postgres://prod/db'
  STRIPE_SECRET=sk_live_51H8xQ2eZvKYlo2C
  EXTRA_FLAG=true
  EXTRA_FLAG=false
  SMTP_HOST=
  SMTP_PASSWORD=changeme-now
  JWT_SIGNING_KEY=short
ENV
target_entries, target_errors = pair.call(target)
findings = EnvAudit.audit(clean, target_entries, clean_err, target_errors)
codes = findings.map { |f| f[:code] }
check(codes.include?("missing_key"), "missing baseline key reported")
check(codes.include?("extra_key"), "extra key warning reported")
check(codes.include?("duplicate_key"), "duplicate key reported")
check(codes.include?("empty_value"), "empty value reported")
check(codes.include?("placeholder_value"), "placeholder value reported")
check(codes.include?("weak_secret"), "short secret reported")
count += 6

summary = EnvAudit.summarize(findings) if EnvAudit.respond_to?(:summarize)
summary ||= { errors: findings.count { |f| f[:level] == "error" }, warnings: findings.count { |f| f[:level] == "warning" } }
check(summary[:errors] >= 5 && summary[:warnings] >= 1, "summary counts")
count += 1

lv, = pair.call("API_TOKEN=" + "a" * 24 + "\n")
check(EnvAudit.audit([], lv).any? { |f| f[:code] == "low_variety_secret" && f[:level] == "warning" }, "single class secret warned")
count += 1

formatted = findings.map { |f| EnvAudit.respond_to?(:format_finding) ? "" : f[:detail] }.join(" ") + findings.map { |f| f[:detail] }.join(" ")
check(!formatted.include?("sk_live_51H8xQ2eZvKYlo2C"), "raw secret never in finding details")
count += 1

edge_text = File.read(File.join(__dir__, "../samples/edge.env"))
edge_entries, edge_errors = pair.call(edge_text)
check(edge_entries.any? { |e| e[:key] == "APP_ENV" && e[:value] == "staging" }, "export and double quotes parsed")
check(edge_entries.any? { |e| e[:key] == "DATABASE_URL" && e[:value].start_with?("postgres://edge") }, "single quotes parsed")
check(edge_errors.map { |e| e[:code] }.sort == ["bad_key", "syntax"], "edge fixture errors collected")
count += 3

edge_findings = EnvAudit.audit([], edge_entries, [], edge_errors)
edge_codes = edge_findings.map { |f| f[:code] }
check(edge_codes.include?("low_variety_secret"), "edge fixture flags single-class token")
check(edge_codes.include?("placeholder_value"), "edge fixture flags angle-bracket placeholder")
count += 2

puts "ok: #{count} env drift checks"
