require_relative "../lib/env_parse"
require_relative "../lib/env_audit"
require_relative "../env_drift"

def check(cond, label)
  raise "FAIL: #{label}" unless cond
end

count = 0
base = <<~ENV
  APP_ENV=production
  DATABASE_URL=postgres://base/db
  STRIPE_SECRET=replace-me
  MAX_UPLOAD_MB=25
ENV
clean, clean_err = EnvParse.parse(base)
check(clean.length == 4 && clean_err.empty?, "parse clean baseline")
count += 1
check(EnvAudit.audit(clean, clean).empty?, "identical env has no findings")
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
target_entries, target_errors = EnvParse.parse(target)
errors, errs = EnvParse.parse("NOT A VALID LINE\n")
check(errors.empty? && errs.length == 1 && errs[0][:code] == "syntax", "syntax error captured")
count += 1
badkey, badkey_err = EnvParse.parse("9BAD=value\n")
check(badkey.empty? && badkey_err[0][:code] == "bad_key", "bad key rejected")
count += 1
findings = EnvAudit.audit(clean, target_entries, clean_err, target_errors)
codes = findings.map { |f| f[:code] }
check(codes.include?("missing_key"), "missing baseline key reported")
check(codes.include?("extra_key"), "extra key warning reported")
check(codes.include?("duplicate_key"), "duplicate key reported")
check(codes.include?("empty_value"), "empty value reported")
check(codes.include?("placeholder_value"), "placeholder value reported")
check(codes.include?("weak_secret"), "short secret reported")
count += 6
summary = summarize(findings)
check(summary[:errors] >= 5 && summary[:warnings] >= 1, "summary counts")
count += 1
lv, = EnvParse.parse("API_TOKEN=" + "a" * 24 + "\n")
lv_findings = EnvAudit.audit([], lv)
check(lv_findings.any? { |f| f[:code] == "low_variety_secret" && f[:level] == "warning" }, "single class secret warned")
count += 1
reuse, = EnvParse.parse("API_TOKEN=Abcdef1234567890XYZ\nDB_PASSWORD=Abcdef1234567890XYZ\n")
reuse_findings = EnvAudit.audit([], reuse)
check(reuse_findings.any? { |f| f[:code] == "reused_secret" }, "reused secret detected")
count += 1
check(reuse_findings.none? { |f| f[:code] == "weak_secret" || f[:code] == "placeholder_value" }, "strong secret passes strength checks")
count += 1
formatted = findings.map { |f| format_finding(f) }.join(" ") + reuse_findings.map { |f| format_finding(f) }.join(" ")
check(!formatted.include?("sk_live_51H8xQ2eZvKYlo2C"), "raw secret never printed")
check(!formatted.include?("Abcdef1234567890XYZ"), "reused secret value never printed")
count += 2
missing_pos = findings.index { |f| f[:code] == "missing_key" }
last_located = findings.rindex { |f| !f[:line].nil? }
check(last_located.nil? || missing_pos.nil? || missing_pos > last_located, "missing keys sorted after located findings")
count += 1
base_ph, = EnvParse.parse("SMTP_PASSWORD=base\n")
ph_target, = EnvParse.parse("SMTP_PASSWORD=changeme-now\n")
check(EnvAudit.audit(base_ph, ph_target).map { |f| f[:code] } == ["placeholder_value"], "placeholder secret is not double-reported as weak")
count += 1
json_text = JSON.generate({ summary: summary, findings: findings })
check(json_text.include?("missing_key"), "findings serialize as JSON")
count += 1
puts "ok: #{count} env drift checks"
