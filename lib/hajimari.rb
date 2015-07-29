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

    def land_parcel_clusters_file
      root.join('land_parcel_clusters.json')
    end

  end

end
