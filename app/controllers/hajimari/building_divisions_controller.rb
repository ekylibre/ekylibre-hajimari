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

class Hajimari::BuildingDivisionsController < Hajimari::StepController
  helper_method :buildings_steps

  def show
    redirect_to action: :edit
  end

  def edit
    current_building_name = params['current_building']
    buildings = load_buildings
    current_building = buildings.fetch('features', []).first
    if current_building_name
      current_building = buildings.fetch('features', []).find do |b| b.fetch('properties', {}).fetch('name', nil) == current_building_name end
    else
      current_building_name = current_building.fetch('properties', {}).fetch('name', nil)
    end

    @buildings = {}
    @buildings[:current_building] = current_building_name
    @buildings[:current_building_internal_id] = current_building.fetch('properties', {}).fetch('internal_id', nil)
    @buildings_geojson = current_building
    @firstrun_geojson = get_divisions current_building

  end

  def switch_building
    redirect_to_building params[:building]
  end

  def update
    redirect_to_next_step
  end

  def compute
    file_saved = false

    unless params[:shape].blank? || params[:attributes][:current_building].blank? || !buildings_steps.find_index(params[:attributes][:current_building]) || !::Charta::GeoJSON.valid?(params[:shape]) || params[:attributes][:current_building_internal_id].blank?

      load_settings(params[:attributes][:current_building])

      if @buildings_geojson['features'].present? && @buildings_geojson['features'].length == 1
        import = find_import(:ekylibre_buildings_json)
        json = JSON.parse(import.read)

        json.fetch('features', {}).each do |k|
          k['properties']['divisions'] = JSON.parse(params[:shape]) if k['properties']['internal_id'] == params[:attributes][:current_building_internal_id].to_i
        end
        import.data = json.to_json
        file_saved = true
      end
    end

    respond_to do |format|
      if file_saved
        format.json { render json: { status: 'OK' }, status: 201 }
      else
        format.json { render json: { error: 'Failed to save' }, status: 500 }
      end
    end
  end

  def report
    import = find_import(:ekylibre_buildings_json)
    import.exist? ? :ok : :missing
  end

  protected

  class GeoJSON
    class << self
      def feat_collection(features)
        {'type' => "FeatureCollection", 'features' => features}
      end

      def feat(properties, geometry)
        {'type' => "Feature", 'properties' => properties, 'geometry' => geometry}
      end

      def poly(coordinates)
        {'type' => "Polygon", 'coordinates' => coordinates}
      end
    end
  end


  def default_division(building)
    building_properties = building.fetch('properties', {})
    division_properties = building_properties.except('internal_id').merge('name' => I18n.t(:main_zone_of, zone: building_properties.fetch('name', ''), scope: 'labels'))
    building_polygon = building.fetch('geometry', {})
    GeoJSON.feat_collection([GeoJSON.feat(division_properties, building_polygon)])
  end

  def ensure_building_has_division(building)
    return with_default_division(building) unless get_divisions(building)
    building
  end

  def get_divisions(building)
    building.fetch('properties', {}).fetch('divisions', nil)
  end

  def with_default_division(building)
    building.merge('properties' => building.fetch('properties', {}).merge('divisions' => default_division(building)))
  end

  def buildings_steps
    buildings_geojson = []
    import = find_import(:ekylibre_buildings_json)
    if import.exist?
      buildings = import.read_geojson
      if buildings
        buildings_geojson = buildings.fetch('features', {}).collect { |k| k.fetch('properties', {}).fetch('name', {}) }
      end
    end
    buildings_geojson
  end

  def redirect_to_building(building)
    index = buildings_steps.find_index(building)
    unless index.nil?
      building = buildings_steps.at(index)
      redirect_to action: :edit, current_building: building
    end
  end

  def load_buildings
    file = find_import(:ekylibre_buildings_json)
    return {} unless file.exist? # Fail fast if file does not exist

    buildings_json = file.read_geojson
    unless buildings_json.fetch('features', []).all?(&method(:get_divisions))
      buildings_json = buildings_json.fetch('features', []).map &method(:ensure_building_has_division)
      file.data = GeoJSON.feat_collection(buildings_json).to_json
    end

    buildings_json
  end

  def load_settings(building = nil)
    manifest = Hajimari.load_manifest
    @buildings = manifest[:buildings] || {}
    import = find_import(:ekylibre_buildings_json)
    if import.exist?
      buildings_geojson = import.read_geojson
      building = buildings_steps[0] if building.nil?

      if building && buildings_steps.find_index(building)
        buildings_geojson['features'].select! { |k| k['properties']['name'] == building }
      end

      @buildings_geojson = buildings_geojson

      @buildings[:current_building] = building
      @buildings[:current_building_internal_id] = @buildings_geojson.try(:[], 'features').collect { |k| k.try(:[], 'properties').try(:[], 'internal_id') }.first if @buildings_geojson.try(:[], 'features')

      building_divisions = @buildings_geojson['features'].collect { |k| k.fetch('properties', {}).fetch('divisions', {}) } if @buildings_geojson.try(:[], 'features')

      unless building_divisions.nil?
        if building_divisions.length.nonzero? && ::Charta::GeoJSON.valid?(building_divisions.first)
          @firstrun_geojson = building_divisions.first
        else
          @firstrun_geojson = @buildings_geojson

          if @firstrun_geojson.try(:[], 'features')
            @firstrun_geojson['features'].each_with_index do |k, v|
              @firstrun_geojson['features'][v]['properties'] = k['properties'].except('internal_id', 'name').deep_stringify_keys.merge('name': I18n.t(:main_zone_of, zone: k['properties']['name'], scope: 'labels'))
            end
          end
        end
      end
    end

    manifest
  end
end
