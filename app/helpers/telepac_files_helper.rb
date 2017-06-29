module TelepacFilesHelper
  def country_is_in_france?
    @france_with_dom_array.include? Hajimari.load_manifest[:preferences][:country].to_sym
  end
end
