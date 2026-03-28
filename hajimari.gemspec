# frozen_string_literal: true

require_relative 'lib/hajimari/version'

Gem::Specification.new do |spec|
  spec.name = 'hajimari'
  spec.version = Hajimari::VERSION
  spec.authors = ['Ekylibre developers']
  spec.email = ['dev@ekylibre.com']

  spec.summary = 'Graphical first-run plugin for Ekylibre'

  spec.required_ruby_version = '>= 2.6.0'
  spec.homepage = 'https://www.ekylibre.com'

  # Prevent pushing this gem to RubyGems.org. To allow pushes either set the 'allowed_push_host'
  # to allow pushing to a single host or delete this section to allow pushing to any host.
  if spec.respond_to?(:metadata)
    spec.metadata['allowed_push_host'] = 'https://gems.ekylibre.dev'

    spec.metadata['homepage_uri'] = spec.homepage
    spec.metadata['source_code_uri'] = 'https://www.gitlab.com/ekylibre/ekylibre_plugin_system'
  else
    raise StandardError.new('RubyGems 2.0 or newer is required to protect against public gem pushes.')
  end

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.glob(%w[{abaci,app,bin,config,lib}/**/* *.gemspec Gemfile Rakefile *.md])

  spec.require_paths = ['lib']
  spec.add_development_dependency 'minitest', '~> 5.14'
  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rubocop', '1.11.0'
end
