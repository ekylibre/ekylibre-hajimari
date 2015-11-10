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

class Hajimari::CultivableZonesController < Hajimari::StepController
  def show
    redirect_to action: :edit
  end

  def edit
    load_settings
  end

  def compute
    file_saved = false

    unless params['shape'].blank?
      import = find_import(:ekylibre_cultivable_zones_json)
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

  def report
    import = find_import(:ekylibre_cultivable_zones_json)
    import.exist? ? :ok : :missing
  end

  protected

  def load_settings
    manifest = Hajimari.load_manifest

    # @parcels_geojson = read_geojson(:ekylibre_cap_land_parcels_json)

    @firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}

    # if empty, load geometries from parcels
    # if @firstrun_geojson.empty? && !@parcels_geojson.nil?
    #   @firstrun_geojson = @parcels_geojson
    #   @firstrun_geojson['features'].each { |k| k['properties']['name'] = nil }
    # end

    # if user hasn't his own shapes.
    if @firstrun_geojson.empty?
      telepac_file = TelepacFile.find_or_initialize
      if telepac_file.exist?
        cap_geojson = telepac_file.as_geojson(of: :land_parcels)
        @firstrun_geojson = cap_geojson
=begin
      else
        @firstrun_geojson = read_geojson(:ekylibre_cap_land_parcel_clusters_json) || {}
        if @firstrun_geojson['features'].present?
          @firstrun_geojson['features'].each_with_index do |feature, index|
            feature['properties'] ||= {}
            name = feature['properties']['name']
            if name.blank?
              feature['properties']['name'] = "##{index + 1}"
            else
              feature['properties']['name'] = "#{name} (##{index + 1})"
            end
          end
        end
=end
      end
    end

    manifest
  end
end
