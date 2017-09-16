# coding: utf-8

$LOAD_PATH.push File.expand_path('../lib', __FILE__)

require 'hajimari/version'

Gem::Specification.new do |s|
  s.name        = 'ekylibre-hajimari'
  s.version     = Hajimari::VERSION
  s.authors     = ['Brice Texier', 'Nicolas Procureur', 'Alexandre Lécuelle']
  s.email       = ['brice@ekylibre.com', 'nprocureur@ekylibre.com', 'alecuelle@ekylibre.com']
  s.homepage    = 'https://github.com/ekylibre/ekylibre-hajimari'
  s.summary     = 'First-run interface'
  s.license     = 'MIT'

  s.files = Dir['{app,config,lib}/**/*', 'abaci/*', 'Rakefile', 'README.rdoc']

  s.add_dependency 'ekylibre-cap'
  s.add_dependency 'sass-rails', '~> 5.0'
  s.add_dependency 'coffee-rails', '~> 4.1'
end
