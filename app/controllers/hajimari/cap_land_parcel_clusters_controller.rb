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

class Hajimari::CapLandParcelClustersController < Hajimari::StepController
  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def compute
    file_saved = false
    unless params['shape'].blank?
      import = find_import(:ekylibre_cap_land_parcel_clusters_json)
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
    import = find_import(:ekylibre_cap_land_parcel_clusters_json)
    import.exist? ? :ok : :missing
  end

  protected

  def load_settings
    manifest = Hajimari.load_manifest

    # load user-defined shapes
    @firstrun_geojson = read_geojson(:ekylibre_cap_land_parcel_clusters_json) || {}

    # if user hasn't his own shapes.
    telepac_file = TelepacFile.find_or_initialize
    if telepac_file.exist?
      cap_geojson = telepac_file.as_geojson(of: :land_parcel_clusters)
      @firstrun_geojson = cap_geojson if @firstrun_geojson.empty?
      @clusters_geojson = cap_geojson
    end

    manifest
  end
end
