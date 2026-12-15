require_relative "lib/cryopg/version"
Gem::Specification.new do |s|
  s.name = "cryopg-ruby-lab"
  s.version = CryoPG::VERSION
  s.summary = "Ruby engineering learning and experimentation toolkit"
  s.authors = ["CryoPG"]
  s.homepage = "https://github.com/Pierreg99/CryoPG-Ruby-Lab"
  s.required_ruby_version = ">= 3.3"
  s.files = Dir["lib/**/*.rb", "exe/*", "README.md"]
  s.bindir = "exe"
  s.executables = ["cryo-ruby", "cryo-software"]
  s.require_paths = ["lib"]
  s.add_dependency "csv", ">= 3.2", "< 4"
end
