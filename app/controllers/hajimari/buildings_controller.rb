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

class Hajimari::BuildingsController < Hajimari::StepController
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
    file_saved = false

    if params['shape'].present?
      import = find_import(:ekylibre_buildings_json)
      buildings = Hajimari::Building.from_geojson_collection JSON.parse(params['shape'].to_s)
      buildings.select {|b| b.divisions.empty?}.each(&:add_default_division)

      if buildings.all? &:valid?
        import.data = GeoJSON.feat_collection(*buildings).to_json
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

  def load_settings
    manifest = Hajimari.load_manifest
    @buildings = manifest[:buildings] || {}

    # load user-defined shapes
    @firstrun_geojson = read_geojson(:ekylibre_buildings_json)

    @cultivable_zones_geojson = read_geojson(:ekylibre_cultivable_zones_json) || Hajimari.country_shape_geo_json

    manifest
  end
end
