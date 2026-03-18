# frozen_string_literal: true

require_relative "lib/gh_workflow_stats/version"

Gem::Specification.new do |spec|
  spec.name = "gh-workflow-stats"
  spec.version = GhWorkflowStats::VERSION
  spec.authors = ["RoshniCar"]
  spec.email = ["roshnikalai30@gmail.com"]

  spec.summary = "CLI to check GitHub Actions workflow run times and success rates"
  spec.description = "A minimal CLI tool to analyze your GitHub Actions workflows. See run times, success rates, and failure trends at a glance."
  spec.homepage = "https://github.com/RoshniCar/gh-workflow-stats"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.glob("{bin,lib}/**/*") + %w[README.md LICENSE.txt CHANGELOG.md]
  spec.bindir = "bin"
  spec.executables = ["gh-workflow-stats"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rubocop", "~> 1.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
