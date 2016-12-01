module Hajimari
  class Engine < ::Rails::Engine
    initializer "hajimari.assets.precompile" do |app|
      app.config.assets.precompile += %w{ hajimari.scss hajimari.js }
    end

    initializer :i18n do |app|
      app.config.i18n.load_path += Dir[Hajimari::Engine.root.join('config', 'locales', '*.yml')]
    end
  end
end
