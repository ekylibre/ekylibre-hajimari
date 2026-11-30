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
  class EquipmentsController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      load_settings
    end

    def update
      redirect_to_next_step
    end

    def compute
      load_settings
      if params[:equipment].present?
        equipment = ::Hajimari::Equipment.new(params.require(:equipment).permit(*%i[name type zone]).to_h)
        if equipment.valid?
          @equipments.unshift(equipment)
          import = find_import(:ekylibre_equipments_json)
          import.data = @equipments.to_json
        end
      end

      respond_to do |format|
        format.turbo_stream
      end
    end

    def destroy
      load_settings
      if params[:id].present?
        @equipments = @equipments.reject { |k| k.id == params[:id] }
        import = find_import(:ekylibre_equipments_json)
        if @equipments.empty?
          import.destroy
        else
          import.data = @equipments.to_json
        end
      end
      respond_to do |format|
        format.turbo_stream { render 'compute' }
      end
    end

    protected

      def load_settings
        manifest = Hajimari.load_manifest

        zones = []

        import = find_import(:ekylibre_buildings_json)
        if import.exist?
          zones_geojson = import.read_geojson
          if zones_geojson
            zones_geojson.fetch('features', {}).each do |building|
              building_divisions = building.fetch('properties', {}).fetch('divisions', {}).fetch('features', {}).compact
              if !building_divisions.empty? && ::Geo::GeoJSON.valid?(building_divisions.first)
                building_divisions.collect! { |b| b.fetch('properties', {}).fetch('name', {}) }.flatten!
                zones << [building.fetch('properties', {}).fetch('name', {}), building_divisions]
              end
            end

          end
        end

        import = find_import(:ekylibre_cultivable_zones_json)
        if import.exist?
          json = import.read_geojson
          if json.present? && json.key?('features') && json['features'].is_a?(Array)
            zones << [:cultivable_zones.tl, json['features'].collect { |k|
   k.fetch('properties', {}).fetch('name', {}) }.flatten]
          end
        end

        @zones = []
        @zones = zones unless zones.empty?

        @equipments = []
        import = find_import(:ekylibre_equipments_json)
        if import.exist?
          @equipments = import.read_json.collect do |equipment|
            equipment.delete(:zone) unless @zones.include? equipment[:zone]
            ::Hajimari::Equipment.new(equipment)
          end
        end

        manifest
      end
  end
end
