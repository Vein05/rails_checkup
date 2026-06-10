# frozen_string_literal: true

require "optparse"

require "rails_checkup/checks/brakeman"
require "rails_checkup/environment"
require "rails_checkup/report"
require "rails_checkup/reporters/json"
require "rails_checkup/reporters/text"

module RailsCheckup
  class CLI
    USAGE_EXIT = 64

    def initialize(argv, stdout: $stdout, stderr: $stderr, root: Dir.pwd)
      @argv = argv
      @stdout = stdout
      @stderr = stderr
      @root = root
    end

    def call
      options = parse_options
      root = File.expand_path(options[:path] || @root)
      environment = Environment.new(root: root, working_directory: @root).to_h
      result = Checks::Brakeman.new(root: root).call
      report = Report.new(
        findings: result.findings,
        tools: { "brakeman" => result.tool },
        environment: environment
      )

      output = render(report, options)
      write_output(output, options)

      exit_code(report, options)
    rescue OptionParser::ParseError => error
      @stderr.puts "rails_checkup: #{error.message}"
      @stderr.puts parser
      USAGE_EXIT
    end

    private

    def parse_options
      @parsed_options = {
        format: "text",
        ci: false,
        strict: false,
        all: false,
        output: nil,
        path: nil
      }

      parser.parse!(@argv)
      parsed_options
    end

    def parser
      @parser ||= OptionParser.new do |opts|
        opts.banner = "Usage: rails_checkup [options]"

        opts.on("--format FORMAT", "text or json") do |value|
          unless %w[text json].include?(value)
            raise OptionParser::InvalidArgument, "--format must be text or json"
          end

          parsed_options[:format] = value
        end

        opts.on("--ci", "Fail on critical findings") do
          parsed_options[:ci] = true
        end

        opts.on("--strict", "Fail on warnings too") do
          parsed_options[:strict] = true
        end

        opts.on("--all", "Show every finding in text output") do
          parsed_options[:all] = true
        end

        opts.on("--output PATH", "Write report to a file") do |value|
          parsed_options[:output] = value
        end

        opts.on("--path PATH", "Scan a Rails app at PATH") do |value|
          parsed_options[:path] = value
        end

        opts.on("-h", "--help", "Show help") do
          @stdout.puts opts
          exit 0
        end
      end
    end

    def parsed_options
      @parsed_options ||= {
        format: "text",
        ci: false,
        strict: false,
        all: false,
        output: nil,
        path: nil
      }
    end

    def render(report, options)
      if options[:format] == "json"
        Reporters::JSON.new(report).render
      else
        Reporters::Text.new(report, all: options[:all]).render
      end
    end

    def write_output(output, options)
      if options[:output]
        File.write(options[:output], output)
      else
        @stdout.write output
      end
    end

    def exit_code(report, options)
      return 2 if report.tool_failed?
      return 1 if options[:strict] && report.any_warning_or_critical?
      return 1 if options[:ci] && report.any_critical?

      0
    end
  end
end
