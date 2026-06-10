require_relative "lib/rails_checkup/version"

Gem::Specification.new do |spec|
  spec.name = "rails_checkup"
  spec.version = RailsCheckup::VERSION
  spec.authors = ["Sugam Panthi"]
  spec.email = ["man359905@gmail.com"]

  spec.summary = "One readable Rails checkup before you deploy."
  spec.description = "Runs Brakeman and turns its findings into a practical report."
  spec.homepage = "https://github.com/Vein05/rails_checkup"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.6"

  spec.files = Dir[
    "CHANGELOG.md",
    "CONTRIBUTING.md",
    "README.md",
    "SECURITY.md",
    "exe/*",
    "lib/**/*.rb"
  ]
  spec.bindir = "exe"
  spec.executables = ["rails_checkup"]
  spec.require_paths = ["lib"]

  spec.add_dependency "brakeman", ">= 5.0", "< 9.0"

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
