# frozen_string_literal: true

module EnvParse
  module_function

  def valid_key?(key)
    return false if key.empty?
    return false unless key[0].match?(/[A-Za-z_]/)
    key.chars.all? { |c| c.match?(/[A-Za-z0-9_]/) }
  end

  def parse(text)
    entries = []
    errors = []
    dq = 34.chr
    sq = 39.chr
    text.each_line.with_index(1) do |raw, line|
      s = raw.strip
      next if s.empty? || s.start_with?("#")
      if s.start_with?("export ") || s.start_with?("export" + 9.chr)
        s = s[7..].to_s.strip
      end
      idx = s.index("=")
      if idx.nil? || idx.zero?
        errors << { level: "error", code: "syntax", key: nil, line: line, detail: "line is not KEY=VALUE" }
        next
      end
      key = s[0...idx].strip
      val = s[(idx + 1)..].to_s.strip
      if val.length >= 2 && ((val.start_with?(dq) && val.end_with?(dq)) || (val.start_with?(sq) && val.end_with?(sq)))
        val = val[1...-1]
      end
      unless valid_key?(key)
        errors << { level: "error", code: "bad_key", key: key, line: line, detail: "key has invalid characters" }
        next
      end
      entries << { key: key, value: val, line: line }
    end
    [entries, errors]
  end
end
