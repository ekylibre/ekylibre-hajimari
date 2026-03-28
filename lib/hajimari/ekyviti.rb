## Ekyviti plan:
# We want to make a lite first-run (for now)
# We want to disable defaults variants and then load a custom variant list
module Hajimari
  class Ekyviti
    class << self
      def default_variant_file
        Hajimari.defaults_catalog_dir.join('ekyviti', 'ekyviti_variants.ods')
      end

      def override_manifest
        Hajimari::Manifest.open do |manifest|
          manifest.add_import(:ekylibre_variants, default_variant_file)
          %i[product_natures product_nature_categories product_nature_variants catalog_items].each do |nature|
            manifest.disable_defaults(nature)
          end
        end
      end
    end
  end
end
