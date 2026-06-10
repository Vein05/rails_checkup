# frozen_string_literal: true

module RailsCheckup
  module Reporters
    class Text
      DEFAULT_LIMIT = 10

      def initialize(report, all: false)
        @report = report
        @all = all
      end

      def render
        lines = []
        lines << "Rails Checkup"
        lines << ""
        lines << completed_checks
        lines << ""
        lines.concat(environment_lines)
        lines << ""
        lines.concat(summary_lines)
        lines << ""
        lines.concat(finding_lines)
        lines << ""
        lines.concat(tool_lines)
        lines.join("\n") + "\n"
      end

      private

      def completed_checks
        "#{@report.tools.size} check attempted: Brakeman"
      end

      def environment_lines
        environment = @report.environment
        return [] if environment.empty?

        ruby = environment.fetch(:ruby, {})
        rails = environment[:rails]
        brakeman = environment[:brakeman]

        lines = ["Environment:"]
        lines << "  Ruby:     #{ruby[:version]} (#{ruby[:engine]}, #{ruby[:platform]})"
        lines << "  Rails:    #{rails ? rails[:version] : "not detected"}"
        lines << "  Brakeman: #{brakeman ? brakeman[:version] : "not detected"}"
        lines << "  Target:   #{environment[:target_path]}" if environment[:target_path]
        if environment[:cross_app_scan]
          lines << "  Note:     cross-app scans are best-effort; run inside the target app bundle for best results."
        end

        lines
      end

      def summary_lines
        summary = @report.summary

        [
          "Summary:",
          "  Critical: #{summary["critical"]}",
          "  Warning:  #{summary["warning"]}",
          "  Info:     #{summary["info"]}"
        ]
      end

      def finding_lines
        findings = visible_findings

        return empty_state if findings.empty?

        lines = ["Fix first:"]
        findings.each_with_index do |finding, index|
          lines.concat(block_for(finding, index + 1))
          lines << "" unless index == findings.length - 1
        end

        hidden_count = @report.sorted_findings.length - findings.length
        if hidden_count.positive?
          lines << ""
          lines << "#{hidden_count} more findings hidden; run --all to show everything."
        end

        lines
      end

      def visible_findings
        return @report.sorted_findings if @all

        @report.sorted_findings.first(DEFAULT_LIMIT)
      end

      def block_for(finding, number)
        lines = []
        lines << "  #{number}. #{finding.severity.capitalize}  #{finding.title}"
        lines << "     Source: #{source_line(finding)}"
        lines << "     Where:  #{finding.file}:#{finding.line}" if finding.file
        lines << "     Code:   #{truncate(finding.code)}" if finding.code
        lines << "     Why:    #{finding.summary}" if finding.summary
        lines << "     Fix:    #{finding.metadata[:fix]}" if finding.metadata && finding.metadata[:fix]
        if finding.source == "brakeman"
          lines << "     Note:   static-analysis warnings can be false positives; review this path."
        end
        lines << "     More:   #{finding.url}" if finding.url
        lines
      end

      def source_line(finding)
        if finding.confidence && !finding.confidence.empty?
          "Brakeman, #{finding.confidence} confidence"
        else
          finding.source
        end
      end

      def tool_lines
        lines = ["Tool notes:"]

        @report.tools.each do |name, status|
          line = "  #{name}: #{status[:status]}"
          line += ", exit #{status[:exit_status]}" if status[:exit_status]
          line += ", #{status[:error]}" if status[:error]
          lines << line
        end

        lines
      end

      def empty_state
        [
          "No findings from Brakeman.",
          "",
          "This does not prove the app is secure. It means this check did not report anything in this run."
        ]
      end

      def truncate(value)
        text = value.to_s.gsub(/\s+/, " ").strip
        return text if text.length <= 120

        "#{text[0, 117]}..."
      end
    end
  end
end
