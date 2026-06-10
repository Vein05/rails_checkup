# frozen_string_literal: true

module RailsCheckup
  class Environment
    attr_reader :root, :working_directory

    def initialize(root:, working_directory: Dir.pwd)
      @root = File.expand_path(root)
      @working_directory = File.expand_path(working_directory)
    end

    def to_h
      {
        ruby: ruby_version,
        target_path: root,
        working_directory: working_directory,
        cross_app_scan: cross_app_scan?,
        rails: rails_version,
        brakeman: brakeman_version
      }
    end

    def cross_app_scan?
      root != working_directory
    end

    private

    def ruby_version
      {
        version: RUBY_VERSION,
        engine: RUBY_ENGINE,
        platform: RUBY_PLATFORM
      }
    end

    def brakeman_version
      spec = Gem::Specification.find_all_by_name("brakeman").max_by(&:version)
      return nil unless spec

      {
        version: spec.version.to_s,
        path: spec.full_gem_path
      }
    end

    def rails_version
      version = rails_version_from_lockfile
      return nil unless version

      { version: version }
    end

    def rails_version_from_lockfile
      lockfile = File.join(root, "Gemfile.lock")
      return nil unless File.file?(lockfile)

      File.foreach(lockfile) do |line|
        match = line.match(/\A    rails \(([^)]+)\)/)
        return match[1] if match
      end

      nil
    end
  end
end

