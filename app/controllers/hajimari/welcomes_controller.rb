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

class Hajimari::WelcomesController < Hajimari::StepController
  def show
    redirect_to action: :edit
  end

  def edit
    manifest = { preferences: { country: 'fr', language: 'fra', currency: 'EUR' } }.deep_merge(load_manifest)
    company = manifest[:company] || {}
    company[:name] ||= request.host.split(/\./).first.humanize
    company = {
      company_name: company[:name],
      company_creation_date: company[:born_at],
      siret_number: company[:siret_number],
      address: company[:mail_line_4],
      city: company[:mail_line_6],
      phone_number: company[:phone],
      user: current_user,
    }
    preferences = manifest[:preferences] || {}
    preferences = preferences.slice(:country, :language, :currency)

    @done = check_if_done(preferences) == :ok

    pref = Hajimari.proposed_preference
    pref.value = true
    pref.save!

    @settings = @preferences.slice(:country, :language, :currency)
    # Enhance with browser detection
    @settings[:country] ||= 'fr'
    @settings[:language] ||= 'fra'
    @settings[:currency] ||= 'EUR'

    write_manifest(manifest)
  end

  def update
    manifest = load_manifest
    manifest.deep_merge!(preferences: params[:preferences])
    manifest.deep_merge!(company: params[:company])
    write_manifest(manifest)
    current_user.update(language: params[:preferences][:language])
    begin
      born_at = Date.parse(params[:company][:born_at])
    rescue ArgumentError => e
      error = notify_error("born_at_invalid".to_sym.tn)
      return redirect_to action: :edit
    end
    if FRANCE_WITH_DOM.include? load_manifest[:preferences][:country].to_sym
      redirect_to_next_step
    else
      redirect_to_step(:activities)
    end
  end

  def report
    manifest = load_manifest
    preferences = manifest[:preferences] || {}
    check_if_done(preferences)
  end

  def go
    session[:allow_access_backend] = true
    redirect_to backend_root_path
  end

  private

  def check_if_done(preferences)
    missings = %i[host country language currency].select { |info| preferences[info].blank? }
    missings.any? ? :missing : :ok
  end
end
