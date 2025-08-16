require_relative "../lib/env_parse"
require_relative "../lib/env_audit"

def check(cond, label)
  raise "FAIL: #{label}" unless cond
end

clean, = EnvParse.parse("APP_ENV=production\nDATABASE_URL=postgres://db/app\n")
check(clean.length == 2, "parse two keys")
check(EnvAudit.audit(clean, clean).empty?, "identical env has no findings")
target, = EnvParse.parse("APP_ENV=production\nEXTRA=1\nAPP_ENV=staging\n")
codes = EnvAudit.audit(clean, target).map { |f| f[:code] }
check(codes.include?("missing_key"), "missing key reported")
check(codes.include?("extra_key"), "extra key warning reported")
check(codes.include?("duplicate_key"), "duplicate key reported")
empty_target, = EnvParse.parse("SMTP_HOST=\n")
check(EnvAudit.audit([], empty_target).any? { |f| f[:code] == "empty_value" }, "empty value reported")
ph_target, = EnvParse.parse("SMTP_PASSWORD=changeme-now\n")
check(EnvAudit.audit([], ph_target).any? { |f| f[:code] == "placeholder_value" }, "placeholder reported")
weak_target, = EnvParse.parse("API_TOKEN=short\n")
check(EnvAudit.audit([], weak_target).any? { |f| f[:code] == "weak_secret" && f[:level] == "error" }, "short secret reported")
puts "ok: 8 basic env drift checks"
