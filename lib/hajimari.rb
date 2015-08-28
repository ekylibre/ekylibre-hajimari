module Hajimari

  class << self

    def root
      Ekylibre::Tenant.private_directory.join("plugins", "hajimari")
    end

    def manifest_file
      root.join("manifest.yml")
    end

    def cap_import_file
      root.join('cap_import_file.xml')
    end

    def cap_land_parcel_clusters_file
      root.join('cap_land_parcel_clusters.json')
    end

    def cap_land_parcels_file
      root.join('cap_land_parcels.json')
    end

    def cultivable_zones_file
      root.join('cultivable_zones.json')
    end

    def zones_file
      root.join('zones.json')
    end

    def building_divisions_file(zone = nil)
      root.join("building_divisions.#{zone || '*'}.json")
    end

    def manual_imports_dir
      root.join('imports', 'manual')
    end

    def storages_file
      root.join('storages.json')
    end

  end

end
