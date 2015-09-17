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

class Backend::Hajimari::BuildingDivisionsController < Backend::Hajimari::StepController

  def zones_steps
    zones_geojson = []
    if Hajimari.buildings_file.exist?
      file = File.read(Hajimari.buildings_file)
      unless file.blank?
        zones = JSON.parse(file)
        zones_geojson = zones['features'].collect{ |k| k['properties']['name'] }
      end
    end
    zones_geojson
  end

  def redirect_to_zone(zone)
    index = zones_steps.find_index(zone)
    unless index.nil?
      zone = zones_steps.at(index)
      redirect_to action: :edit, current_zone: zone
     end
  end

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings params['current_zone']
  end

  def switch_building
    redirect_to_zone params[:zone]
  end

  def update
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def compute
    file_saved = false

    unless params[:shape].blank? or params[:attributes][:current_zone].blank? or not zones_steps.find_index(params[:attributes][:current_zone]) or not ::Charta::GeoJSON.valid?(params[:shape]) or params[:attributes][:current_zone_internal_id].blank?

      load_settings params[:attributes][:current_zone]

      if @zones_geojson['features'].present? and @zones_geojson['features'].length == 1

        file = File.read(Hajimari.buildings_file)
        json = JSON.parse(file)

        json.fetch('features',{}).each do |k|
          k['properties']['divisions'] = JSON.parse(params[:shape]) if k['properties']['internal_id'] == params[:attributes][:current_zone_internal_id].to_i
        end

        file_saved = true if File.write Hajimari.buildings_file, json.to_json
      end
    end

    respond_to do |format|
      if file_saved
        format.json { render json: {status: 'OK'}, status: 201 }
      else
        format.json { render json: {error: 'Failed to save'}, status: 500 }
      end
    end
  end

  protected

  def load_settings(zone = nil)
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end
    @zones = (manifest[:zones] || {})
    if Hajimari.buildings_file.exist?
      file = File.read(Hajimari.buildings_file)

      if not file.blank? and ::Charta::GeoJSON.valid?(file)
        zones_geojson = (parse = JSON.parse(file) and parse['features'].any?) ? parse : nil

        if zone.nil?
          zone = zones_steps[0] unless zones_steps.empty?
        end

      end

      if zone and zones_steps.find_index(zone)
        zones_geojson['features'].reject! { |k| k['properties']['name'] != zone }
      end

      @zones_geojson = zones_geojson

      @zones[:current_zone] = zone
      @zones[:current_zone_internal_id] = @zones_geojson.try(:[], 'features').collect {|k| k.try(:[], 'properties').try(:[], 'internal_id') }.first if @zones_geojson.try(:[], 'features')

      building_divisions = @zones_geojson['features'].collect{ |k| k['properties']['divisions'] } if @zones_geojson.try(:[], 'features')

      if not building_divisions.nil?
        if not building_divisions.length == 0 and ::Charta::GeoJSON.valid?(building_divisions.first)
          @firstrun_geojson = building_divisions.first
        else
          @firstrun_geojson = @zones_geojson

          if @firstrun_geojson.try(:[],'features')
            @firstrun_geojson['features'].each_with_index do |k, v|
              @firstrun_geojson['features'][v]['properties'] = k['properties'].except('internal_id', 'name')
            end
          end
        end
      end
    end

    return manifest
  end

end
