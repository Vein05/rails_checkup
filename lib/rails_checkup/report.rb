# frozen_string_literal: true

module RailsCheckup
  class Report
    SEVERITIES = %w[critical warning info].freeze

    attr_reader :findings, :tools, :environment

    def initialize(findings:, tools:, environment: {})
      @findings = findings
      @tools = tools
      @environment = environment
    end

    def summary
      SEVERITIES.each_with_object({}) do |severity, counts|
        counts[severity] = findings.count { |finding| finding.severity == severity }
      end
    end

    def sorted_findings
      findings.sort_by do |finding|
        [
          severity_rank(finding.severity),
          confidence_rank(finding.confidence),
          finding.file.to_s,
          finding.line.to_i,
          finding.title.to_s
        ]
      end
    end

    def any_critical?
      findings.any? { |finding| finding.severity == "critical" }
    end

    def any_warning_or_critical?
      findings.any? { |finding| %w[critical warning].include?(finding.severity) }
    end

    def tool_failed?
      tools.values.any? { |tool| tool[:status] == "failed" }
    end

    private

    def severity_rank(severity)
      { "critical" => 0, "warning" => 1, "info" => 2 }.fetch(severity, 3)
    end

    def confidence_rank(confidence)
      { "high" => 0, "medium" => 1, "weak" => 2 }.fetch(confidence.to_s.downcase, 3)
    end
  end
end
