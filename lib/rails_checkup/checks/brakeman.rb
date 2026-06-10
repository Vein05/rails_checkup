# frozen_string_literal: true

require "fileutils"

require "rails_checkup/command"
require "rails_checkup/finding"
require "rails_checkup/parsers/brakeman_json"

module RailsCheckup
  module Checks
    class Brakeman
      Result = Struct.new(:findings, :tool, keyword_init: true)

      def initialize(root:)
        @root = root
      end

      def call
        FileUtils.mkdir_p(output_dir)
        FileUtils.rm_f(output_path)
        command = brakeman_command
        result = Command.capture(*command, chdir: @root)

        if File.exist?(output_path)
          findings = Parsers::BrakemanJSON.new(output_path).findings
          return Result.new(findings: findings, tool: tool_status(result, "ok"))
        end

        Result.new(
          findings: [tool_error(result)],
          tool: tool_status(result, "failed")
        )
      rescue Gem::Exception => error
        Result.new(
          findings: [missing_brakeman(error)],
          tool: { status: "failed", exit_status: 127, version: nil, error: error.message }
        )
      rescue JSON::ParserError, SystemCallError => error
        Result.new(
          findings: [invalid_output(error)],
          tool: { status: "failed", exit_status: 2, version: brakeman_version, error: error.message }
        )
      end

      private

      def brakeman_command
        [
          Gem.bin_path("brakeman", "brakeman"),
          "--quiet",
          "--no-pager",
          "--no-exit-on-warn",
          "--format",
          "json",
          "--output",
          output_path,
          "."
        ]
      end

      def output_dir
        File.join(@root, "tmp", "rails_checkup")
      end

      def output_path
        File.join(output_dir, "brakeman.json")
      end

      def tool_status(result, status)
        {
          status: status,
          exit_status: result.exit_status,
          version: brakeman_version,
          error: result.stderr.to_s.strip.empty? ? nil : result.stderr.to_s.strip
        }
      end

      def brakeman_version
        spec = Gem::Specification.find_all_by_name("brakeman").max_by(&:version)
        spec && spec.version.to_s
      end

      def tool_error(result)
        Finding.new(
          id: "tool-error:brakeman",
          source: "rails_checkup",
          kind: "Tool Error",
          severity: "info",
          title: "Brakeman could not run",
          summary: result.stderr.to_s.strip,
          metadata: { exit_status: result.exit_status }
        )
      end

      def missing_brakeman(error)
        Finding.new(
          id: "tool-error:brakeman",
          source: "rails_checkup",
          kind: "Tool Error",
          severity: "info",
          title: "Brakeman is not available",
          summary: "Install rails_checkup through Bundler so its Brakeman dependency is available.",
          metadata: { error: error.message }
        )
      end

      def invalid_output(error)
        Finding.new(
          id: "tool-error:brakeman",
          source: "rails_checkup",
          kind: "Tool Error",
          severity: "info",
          title: "Brakeman output could not be parsed",
          summary: "Brakeman ran, but rails_checkup could not read its JSON output.",
          metadata: { error: error.message }
        )
      end
    end
  end
end
