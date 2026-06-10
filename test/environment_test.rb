# frozen_string_literal: true

require "tmpdir"
require "test_helper"

class EnvironmentTest < Minitest::Test
  def test_reports_ruby_and_brakeman_versions
    environment = RailsCheckup::Environment.new(root: Dir.pwd).to_h

    assert_equal RUBY_VERSION, environment[:ruby][:version]
    assert_equal Dir.pwd, environment[:target_path]
    assert_equal false, environment[:cross_app_scan]
    assert environment.key?(:brakeman)
  end

  def test_detects_cross_app_scan
    Dir.mktmpdir do |target|
      environment = RailsCheckup::Environment.new(root: target, working_directory: Dir.pwd).to_h

      assert_equal true, environment[:cross_app_scan]
      assert_equal File.expand_path(target), environment[:target_path]
    end
  end

  def test_detects_rails_version_from_lockfile
    Dir.mktmpdir do |target|
      File.write(File.join(target, "Gemfile.lock"), <<~LOCK)
        GEM
          specs:
            rails (8.0.2)
      LOCK

      environment = RailsCheckup::Environment.new(root: target).to_h

      assert_equal "8.0.2", environment[:rails][:version]
    end
  end
end

