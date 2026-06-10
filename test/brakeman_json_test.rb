# frozen_string_literal: true

require "test_helper"

class BrakemanJSONTest < Minitest::Test
  include FixturePath

  def test_parses_brakeman_warnings_into_findings
    findings = RailsCheckup::Parsers::BrakemanJSON.new(fixture_path("brakeman.json")).findings

    assert_equal 5, findings.length
    assert_equal "brakeman:sql-1", findings.first.id
    assert_equal "Possible SQL injection", findings.first.title
    assert_equal "critical", findings.first.severity
    assert_equal "high", findings.first.confidence
    assert_equal "Use parameter binding or Rails hash conditions.", findings.first.metadata[:fix]
  end

  def test_medium_confidence_brakeman_warning_is_warning
    findings = RailsCheckup::Parsers::BrakemanJSON.new(fixture_path("brakeman.json")).findings
    xss = findings.find { |finding| finding.kind == "Cross Site Scripting" }

    assert_equal "warning", xss.severity
    assert_equal "Possible cross-site scripting", xss.title
  end
end

