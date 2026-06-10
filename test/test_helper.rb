# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "rails_checkup"
require "rails_checkup/finding"
require "rails_checkup/report"
require "rails_checkup/reporters/json"
require "rails_checkup/reporters/text"
require "rails_checkup/parsers/brakeman_json"
require "rails_checkup/environment"

module FixturePath
  def fixture_path(name)
    File.expand_path("fixtures/#{name}", __dir__)
  end
end
