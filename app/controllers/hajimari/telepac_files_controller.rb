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

class Hajimari::TelepacFilesController < Hajimari::StepController
  has_import :telepac_statement

  def show
    redirect_to action: :edit
  end

  def edit
    @telepac_file = Hajimari::TelepacFile.find_or_initialize
  end

  def update
    redirect_to_next_step
  end

  def upload
    @telepac_file = Hajimari::TelepacFile.find_or_initialize
    @telepac_file.document = params[:telepac_file_test]
    @telepac_file.save

    if remotipart_submitted?

      unless @telepac_file.document.blank?
        begin

          @telepac_file.update_manifest

	        manifest = load_manifest
          manifest[:company] ||= {}

          # Sets company infos
          if @telepac_file.valid? &&
              @telepac_file.infos.try(:[], :demandeur).try(:[], :identification_societe).try(:[], :exploitation)
            manifest[:company][:name] ||= @telepac_file.infos[:demandeur][:identification_societe][:exploitation]
          end

          # Sets activities
          manifest[:company][:activities] ||= []
          manifest[:company][:activities] = @telepac_file.activities
          manifest[:preferences] ||= {}
          manifest[:preferences][:create_activities_from_telepac] = true

          # Sets cultivable_zones
          cultivable_zones = read_geojson(:ekylibre_cultivable_zones_json)
          unless cultivable_zones
            @telepac_file.sort_islets!
            write_geojson(:ekylibre_cultivable_zones_json, @telepac_file.islets_geojson.to_json)
          end

          write_manifest(manifest)
        rescue
          nil
        end
      end
    end

    respond_to do |format|
      format.js
    end
  end

  def map
    @telepac_file = Hajimari::TelepacFile.find_or_initialize
    byebug
    respond_to do |format|
      format.html { render(partial: 'map', locals: {onload: true}) }
    end
  end

  def report
    import = Hajimari::TelepacFile.find_or_initialize
    import.exist? ? :ok : :missing
  end
end
