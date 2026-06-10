# frozen_string_literal: true

require "test_helper"

class JSONReporterTest < Minitest::Test
  def test_renders_stable_json_shape
    report = RailsCheckup::Report.new(
      findings: [],
      tools: { "brakeman" => { status: "ok", exit_status: 0 } },
      environment: { ruby: { version: RUBY_VERSION } }
    )
    parsed = JSON.parse(RailsCheckup::Reporters::JSON.new(report).render)

    assert_equal "0.1", parsed["schema_version"]
    assert_equal({ "critical" => 0, "warning" => 0, "info" => 0 }, parsed["summary"])
    assert_equal RUBY_VERSION, parsed["environment"]["ruby"]["version"]
    assert_equal [], parsed["findings"]
    assert_equal "ok", parsed["tools"]["brakeman"]["status"]
  end
end
