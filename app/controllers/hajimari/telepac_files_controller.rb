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
    @telepac_file = TelepacFile.find_or_initialize
    @cap_geojson = []
  end

  def update
    redirect_to_next_step
  end

  def upload
    @telepac_file = TelepacFile.find_or_initialize
    @cap_geojson = []
    if remotipart_submitted?
      uploaded = params[:telepac_file]
      @telepac_file.data = uploaded.read unless uploaded.blank?
    end
    respond_to do |format|
      format.js
    end
  end

  def map
    @telepac_file = TelepacFile.find_or_initialize

    respond_to do |format|
      format.html { render(partial: 'map', locals: { onload: true }) }
    end
  end

  def report
    import = TelepacFile.find_or_initialize
    import.exist? ? :ok : :missing
  end
end
