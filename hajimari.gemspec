$:.push File.expand_path("../lib", __FILE__)

# Maintain your gem's version:
require "hajimari/version"

Gem::Specification.new do |s|
  s.name        = 'hajimari'
  s.version     = FooBar::VERSION
  s.authors     = ["Alexandre Lécuelle"]
  s.email       = ["alecuelle@ekylibre.com"]
  s.homepage    = "https://forge.ekylibre.com/projects/hajimari/repository"
  s.summary     = "First run"
  s.description = "First run"
  s.license     = "MIT"

  s.files = Dir["{app,config,db,lib}/**/*", "abaci/*", "Rakefile", "README.rdoc"]
end
