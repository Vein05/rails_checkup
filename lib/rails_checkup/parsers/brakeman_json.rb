# frozen_string_literal: true

require "json"

require "rails_checkup/finding"
require "rails_checkup/narrators/brakeman"

module RailsCheckup
  module Parsers
    class BrakemanJSON
      def initialize(path)
        @path = path
      end

      def findings
        warnings.map { |warning| build_finding(warning) }
      end

      private

      def warnings
        JSON.parse(File.read(@path)).fetch("warnings", [])
      end

      def build_finding(warning)
        narration = Narrators::Brakeman.new(warning)

        Finding.new(
          id: "brakeman:#{warning["fingerprint"] || fallback_id(warning)}",
          source: "brakeman",
          kind: warning["warning_type"],
          severity: severity(warning),
          confidence: warning["confidence"].to_s.downcase,
          title: narration.title,
          summary: narration.summary,
          file: warning["file"],
          line: warning["line"],
          code: warning["code"],
          url: warning["link"],
          metadata: {
            message: warning["message"],
            fix: narration.fix,
            cwe_id: warning["cwe_id"]
          }
        )
      end

      def severity(warning)
        return "critical" if high_confidence?(warning) && dangerous?(warning)

        "warning"
      end

      def high_confidence?(warning)
        warning["confidence"].to_s.downcase == "high"
      end

      def dangerous?(warning)
        Narrators::Brakeman::TOP_WARNINGS.key?(warning["warning_type"].to_s)
      end

      def fallback_id(warning)
        [warning["warning_type"], warning["file"], warning["line"], warning["code"]].join(":")
      end
    end
  end
end
