$:.push File.expand_path("../lib", __FILE__)

require "hajimari/version"

Gem::Specification.new do |s|
  s.name        = 'hajimari'
  s.version     = Hajimari::VERSION
  s.authors     = ["Brice Texier", "Nicolas Procureur", "Alexandre Lécuelle"]
  s.email       = ["brice@ekylibre.com", "nprocureur@ekylibre.com", "alecuelle@ekylibre.com"]
  s.homepage    = "https://forge.ekylibre.com/projects/hajimari/repository"
  s.summary     = "First run"
  s.description = "First run"
  s.license     = "MIT"

  s.files = Dir["{app,config,lib}/**/*", "abaci/*", "Rakefile", "README.rdoc"]

  s.add_dependency "cap"
  s.add_dependency "sass-rails", "~> 5.0"
  s.add_dependency "coffee-rails", "~> 4.1.0"
end
