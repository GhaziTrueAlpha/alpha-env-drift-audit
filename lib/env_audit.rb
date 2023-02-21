# frozen_string_literal: true

module EnvAudit
  module_function

  def audit(base_entries, target_entries, base_errors = [], target_errors = [])
    findings = []
    base_errors.each { |e| findings << e.merge(level: "error") }
    target_errors.each { |e| findings << e.merge(level: "error") }
    base_map = {}
    base_entries.each { |e| base_map[e[:key]] = e[:value] }
    seen = {}
    target_entries.each do |e|
      k = e[:key]
      ln = e[:line]
      if seen.key?(k)
        findings << { level: "error", code: "duplicate_key", key: k, line: ln, detail: "first defined on line " + seen[k].to_s }
        next
      end
      seen[k] = ln
      if !base_map.key?(k)
        findings << { level: "warning", code: "extra_key", key: k, line: ln, detail: "not present in baseline" }
      end
    end
    base_map.each_key do |k|
      next if seen.key?(k)
      findings << { level: "error", code: "missing_key", key: k, line: nil, detail: "required by baseline but absent" }
    end
    findings.sort_by { |f| [f[:line] || 0, f[:code], f[:key].to_s] }
  end
end
