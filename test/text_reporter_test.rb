# frozen_string_literal: true

require "test_helper"

class TextReporterTest < Minitest::Test
  def test_renders_fix_first_report
    report = RailsCheckup::Report.new(findings: [finding], tools: { "brakeman" => { status: "ok", exit_status: 0 } })
    output = RailsCheckup::Reporters::Text.new(report).render

    assert_includes output, "Rails Checkup"
    assert_includes output, "Fix first:"
    assert_includes output, "Source: Brakeman, high confidence"
    assert_includes output, "Fix:    Use parameter binding"
    assert_includes output, "static-analysis warnings can be false positives"
  end

  def test_renders_empty_state_without_security_claim
    report = RailsCheckup::Report.new(findings: [], tools: { "brakeman" => { status: "ok", exit_status: 0 } })
    output = RailsCheckup::Reporters::Text.new(report).render

    assert_includes output, "No findings from Brakeman."
    assert_includes output, "This does not prove the app is secure."
  end

  private

  def finding
    RailsCheckup::Finding.new(
      id: "brakeman:sql",
      source: "brakeman",
      kind: "SQL Injection",
      severity: "critical",
      confidence: "high",
      title: "Possible SQL injection",
      summary: "User input may be reaching a SQL query.",
      file: "app/controllers/search_controller.rb",
      line: 18,
      code: "User.where(\"name = '\#{params[:q]}'\")",
      url: "https://brakemanscanner.org/docs/warning_types/sql_injection/",
      metadata: { fix: "Use parameter binding or Rails hash conditions." }
    )
  end
end
