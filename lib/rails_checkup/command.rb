# frozen_string_literal: true

require "open3"

module RailsCheckup
  class Command
    Result = Struct.new(:stdout, :stderr, :status, keyword_init: true) do
      def success?
        status.success?
      end

      def exit_status
        status.exitstatus
      end
    end

    def self.capture(*argv, chdir: nil)
      stdout, stderr, status = Open3.capture3(*argv, chdir: chdir)
      Result.new(stdout: stdout, stderr: stderr, status: status)
    rescue Errno::ENOENT => error
      Result.new(stdout: "", stderr: error.message, status: FailedStatus.new)
    end

    class FailedStatus
      def success?
        false
      end

      def exitstatus
        127
      end
    end
  end
end

