# frozen_string_literal: true

module EnvParse
  module_function

  def parse(text)
    entries = []
    errors = []
    text.each_line.with_index(1) do |raw, line|
      s = raw.strip
      next if s.empty? || s.start_with?("#")
      idx = s.index("=")
      if idx.nil? || idx.zero?
        errors << { level: "error", code: "syntax", key: nil, line: line, detail: "line is not KEY=VALUE" }
        next
      end
      entries << { key: s[0...idx].strip, value: s[(idx + 1)..].to_s.strip, line: line }
    end
    [entries, errors]
  end
end
