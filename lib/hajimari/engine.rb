module Hajimari
  class Engine < ::Rails::Engine

    initializer "hajimari.assets.precompile" do |app|
      app.config.assets.precompile += %w{ hajimari.scss hajimari.js }
    end
  end
end
