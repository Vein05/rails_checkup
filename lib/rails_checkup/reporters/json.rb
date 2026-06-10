# frozen_string_literal: true

require "json"

module RailsCheckup
  module Reporters
    class JSON
      def initialize(report)
        @report = report
      end

      def render
        ::JSON.pretty_generate(payload) + "\n"
      end

      private

      def payload
        {
          schema_version: "0.1",
          summary: @report.summary,
          environment: @report.environment,
          findings: @report.sorted_findings.map(&:to_h),
          tools: @report.tools
        }
      end
    end
  end
end
