# == License
# Ekylibre - Simple agricultural ERP
# Copyright (C) 2015 Brice Texier
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

module Hajimari
  class StoragesController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      load_settings
    end

    def update
      load_settings
      redirect_to_next_step
    end

    def compute
      file_saved = false

      if params['shape'].present?
        import = find_import(:ekylibre_storages_json)
        import.data = params['shape'].to_s
        file_saved = true
      end

      respond_to do |format|
        if file_saved
          format.json { render json: { status: 'OK' }, status: 201 }
        else
          format.json { render json: { error: 'Failed to save' }, status: 500 }
        end
      end
    end

    protected

      def load_settings
        manifest = Hajimari.load_manifest
        @storages = manifest[:storages] || {}

        reference_geojson = []

        import = find_import(:ekylibre_buildings_json)
        if import.exist?
          buildings_geojson = import.read_geojson
          if buildings_geojson
            building_divisions = buildings_geojson.fetch('features', {}).collect { |k| k['properties']['divisions'] }

            if !building_divisions.empty? && ::Charta::GeoJSON.valid?(building_divisions.first)
              reference_geojson << building_divisions
              reference_geojson.flatten!
            end
          end
        end

        import = find_import(:ekylibre_cap_land_parcels_json)
        if import.exist?
          json = import.read_geojson
          reference_geojson << json if json.present?
        end

        if reference_geojson
          # to ghost layer
          @zones_geojson = reference_geojson.collect { |k| k['features'] }.flatten

          # to dropdown
          @zones = reference_geojson.collect { |b| b['features'].collect { |k| { internal_id: k['properties']['internal_id'],
  name: k['properties']['name'] || k['properties']['id'], level: k['properties']['level'] }.reject { |_, v|
   v.blank? } } }.flatten
        end

        # load user-defined shapes
        @firstrun_geojson = read_geojson(:ekylibre_storages_json)

        manifest
      end
  end
end
