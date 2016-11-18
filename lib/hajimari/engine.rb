module Hajimari
  class Engine < ::Rails::Engine
    isolate_namespace Hajimari

    config.to_prepare do
      Hajimari::HajimariController.helper Rails.application.helpers
    end
  end
end
