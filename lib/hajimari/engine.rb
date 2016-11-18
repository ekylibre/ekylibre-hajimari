module Hajimari
  class Engine < ::Rails::Engine
    isolate_namespace Hajimari

    # config.to_prepare do
    #   Hajimari::BaseController.helper(ActionView::Helpers::ApplicationHelper)
    # end
  end
end
