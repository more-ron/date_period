# frozen_string_literal: true

require_relative "lib/date_period/version"

Gem::Specification.new do |spec|
  spec.name          = "date_period"
  spec.version       = DatePeriod::VERSION
  spec.authors       = ["MoreRon"]
  spec.email         = ["more.ron.too@gmail.com"]
  spec.description   = "DatePeriod provides classes for date related periods."
  spec.summary       = "DatePeriod provides classes for date related periods."
  spec.homepage      = "https://github.com/more-ron/date_period"
  spec.license       = "MIT"

  spec.files         = `git ls-files`.split("\n")
  spec.executables   = spec.files.grep(%r{^bin/}) { |f| File.basename(f) }
  spec.test_files    = spec.files.grep(%r{^(test|spec|features)/})
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency "activesupport"

  spec.add_development_dependency "rake"
  spec.add_development_dependency "rspec"
end
