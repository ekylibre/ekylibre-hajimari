module Hajimari
  class Engine < ::Rails::Engine
    isolate_namespace Hajimari

    config.to_prepare do
      Hajimari::ApplicationController.helper(Hajimari::HajimariHelper)
    end

    initializer :assets do |config|
      # Rails.application.config.assets.precompile += %w{ hajimari.scss }
      # Rails.application.config.assets.precompile += %w{ hajimari.js }
    end
  end
end
