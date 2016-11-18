$:.push File.expand_path("../lib", __FILE__)

# Maintain your gem's version:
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

  s.files = Dir["{app,config,db,lib}/**/*", "Rakefile", "README.rdoc"]
end
