module TelepacFilesHelper
  def country_is_in_france?
    return nil unless Hajimari.load_manifest[:preferences] && Hajimari.load_manifest[:preferences][:country].to_sym
    @france_with_dom_array.include? Hajimari.load_manifest[:preferences][:country].to_sym
  end
end
