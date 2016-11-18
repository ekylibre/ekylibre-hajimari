module Hajimari
  class Engine < ::Rails::Engine
    isolate_namespace Hajimari

    config.to_prepare do
      Hajimari::BaseController.helper(HajimariHelper)
    end
  end
end
