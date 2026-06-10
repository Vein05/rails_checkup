# frozen_string_literal: true

module RailsCheckup
  Finding = Struct.new(
    :id,
    :source,
    :kind,
    :severity,
    :confidence,
    :title,
    :summary,
    :file,
    :line,
    :code,
    :url,
    :metadata,
    keyword_init: true
  ) do
    def to_h
      {
        id: id,
        source: source,
        kind: kind,
        severity: severity,
        confidence: confidence,
        title: title,
        summary: summary,
        file: file,
        line: line,
        code: code,
        url: url,
        metadata: metadata || {}
      }
    end
  end
end

