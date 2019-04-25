module TelepacFilesHelper
  def country_is_in_france?
    manifest = Hajimari::Manifest.load
    country = manifest.fetch(:preferences, {}).fetch(:country, nil)
    return nil unless country

    Hajimari::StepController::FRANCE_WITH_DOM.include? country.to_sym
  end
end
