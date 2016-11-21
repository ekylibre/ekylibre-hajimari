module Hajimari
  class ApplicationController < Backend::BaseController

    # layout 'hajimari'
    layout 'zen'

    def show

      preference = Hajimari.current_step_preference
      if Hajimari::StepController::STEPS.include?(preference.value.to_sym)
        redirect_to controller: "/hajimari/#{preference.value}", action: 'show'
      else
        redirect_to controller: '/hajimari/welcomes', action: 'show'
      end
    end
  end
end
