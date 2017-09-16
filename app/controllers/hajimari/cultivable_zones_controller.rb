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
  class CultivableZonesController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      if read_geojson(:ekylibre_cultivable_zones_json).present?
        @firstrun_geojson = read_geojson(:ekylibre_cultivable_zones_json) || {}
      else
        codes_file = Hajimari.abaci_dir.join('geography', 'country_codes.json')
        countries_file = Hajimari.abaci_dir.join('geography', 'countries.geojson')
        codes = JSON.parse(File.read(codes_file))
        country = Maybe(load_manifest[:preferences])[:country].upcase.or_else('FR')
        iso3 = codes.find { |d| d['alpha-2'] == country }['alpha-3']
        countries = JSON.parse(File.read(countries_file))
        @country_geo_json = countries['features'].find { |f| f['id'] == iso3 }
      end
    end

    def compute
      file_saved = false

      if params['shape'].present?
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
  end
end
