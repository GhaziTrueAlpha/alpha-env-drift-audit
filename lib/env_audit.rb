# frozen_string_literal: true

module EnvAudit
  module_function

  SECRET_WORDS = %w[SECRET TOKEN PASSWORD PASSWD PRIVATE_KEY ACCESS_KEY].freeze
  PLACEHOLDER_PREFIXES = %w[changeme change-me todo replace-me your- your_ placeholder].freeze

  def secret_key?(key)
    up = key.upcase
    return true if up.end_with?("_KEY")
    SECRET_WORDS.any? { |w| up.include?(w) }
  end

  def placeholder?(value)
    v = value.strip.downcase
    return true if PLACEHOLDER_PREFIXES.any? { |p| v.start_with?(p) }
    return true if v.start_with?("<") && v.end_with?(">")
    v.match?(/x{3,}/)
  end

  def mask_value(key, value)
    return "[empty]" if value.empty?
    return "[redacted:#{value.length} chars]" if secret_key?(key)
    value.length <= 24 ? value : value[0, 24] + "..."
  end

  def char_classes(value)
    value.chars.map { |c| c.match?(/[a-z]/) ? "l" : (c.match?(/[A-Z]/) ? "u" : (c.match?(/[0-9]/) ? "d" : "s")) }.uniq.length
  end

  def audit(base_entries, target_entries, base_errors = [], target_errors = [])
    findings = []
    base_errors.each { |e| findings << e.merge(level: "error") }
    target_errors.each { |e| findings << e.merge(level: "error") }
    base_map = {}
    base_entries.each { |e| base_map[e[:key]] = e[:value] }
    seen = {}
    secret_values = {}
    target_entries.each do |e|
      k = e[:key]
      v = e[:value]
      ln = e[:line]
      if seen.key?(k)
        findings << { level: "error", code: "duplicate_key", key: k, line: ln, detail: "first defined on line " + seen[k].to_s }
        next
      end
      seen[k] = ln
      if !base_map.key?(k)
        findings << { level: "warning", code: "extra_key", key: k, line: ln, detail: "not present in baseline" }
      end
      if v.empty?
        findings << { level: "error", code: "empty_value", key: k, line: ln, detail: "value is empty" }
        next
      end
      if placeholder?(v)
        findings << { level: "error", code: "placeholder_value", key: k, line: ln, detail: "value looks like a placeholder: " + mask_value(k, v) }
        next
      end
      next unless secret_key?(k)
      if v.length < 16
        findings << { level: "error", code: "weak_secret", key: k, line: ln, detail: "secret is only " + v.length.to_s + " chars (min 16)" }
      elsif char_classes(v) <= 1
        findings << { level: "warning", code: "low_variety_secret", key: k, line: ln, detail: "secret uses a single character class" }
      end
      if secret_values.key?(v)
        findings << { level: "warning", code: "reused_secret", key: k, line: ln, detail: "same secret value as " + secret_values[v] }
      else
        secret_values[v] = k
      end
    end
    base_map.each_key do |k|
      next if seen.key?(k)
      findings << { level: "error", code: "missing_key", key: k, line: nil, detail: "required by baseline but absent" }
    end
    findings.sort_by { |f| [f[:line] || 1_000_000, f[:code], f[:key].to_s] }
  end
end
