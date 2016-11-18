module Hajimari
  class Engine < ::Rails::Engine
    isolate_namespace Hajimari

    config.to_prepare do
      HajimariController.helper(HajimariHelper)
    end
  end
end
