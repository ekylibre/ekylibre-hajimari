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

class Hajimari::GlobalSettingsController < Hajimari::StepController
  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_manifest
    @company = manifest[:company] || {}
    @preferences = manifest[:preferences] || {}
    @settings = @preferences.slice(:country, :language, :currency)
    # Enhance with browser detection
    @settings[:country] ||= 'fr'
    @settings[:language] ||= 'fra'
    @settings[:currency] ||= 'EUR'
    @company[:name] ||= request.host.split(/\./).first.humanize

    @telepac_file = TelepacFile.find_or_initialize
    if @telepac_file.exist? and @telepac_file.infos.present? and @telepac_file.infos.try(:[], :producteurs).try(:[], :producteur).try(:[], :demandeur).try(:[], :identification_societe).try(:[], :exploitation)
      @company[:name] = @telepac_file.infos[:producteurs][:producteur][:demandeur][:identification_societe][:exploitation]
    end
  end

  def update
    manifest = load_manifest
    manifest.deep_merge!(preferences: params[:preferences])
    manifest.deep_merge!(company: params[:company])
    write_manifest(manifest)
    redirect_to_next_step
  end

  def report
    manifest = load_manifest
    preferences = manifest[:preferences] || {}
    missings = [:country, :language, :currency, :host].select { |info| preferences[info].blank? }
    missings.any? ? :missing : :ok
  end
end
