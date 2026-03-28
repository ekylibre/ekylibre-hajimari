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
  class WelcomesController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      manifest = Manifest.load_with_defaults
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      @welcome = Hajimari::Welcome.from_manifest(manifest, current_user)
      manifest.write
    end

    def update
      manifest = Manifest.load
      @welcome = new_welcome
      if @welcome.save
        company = CompanyInformation.from_manifest(manifest, current_user)
        if @welcome.siren_number.present? && (company_informations = CompanyInformationsService.call(siren: @welcome.siren_number)).any?
          company.assign_attributes(
            company_name: company_informations[:company_name],
            activity_code: company_informations[:activity_code],
            vat_number: company_informations[:vat_number],
            company_creation_date: company_informations[:company_creation_date],
            siret_number: company_informations[:siret_number],
            siren_number: @welcome.siren_number,
            address: company_informations[:address],
            city: company_informations[:city],
            centroid: {
              lat: company_informations[:lat]&.to_f,
              lng: company_informations[:lng]&.to_f,
            }
          )
        else
          company.assign_attributes(siren_number: @welcome.siren_number)
        end
        company.save(validate: false)
        redirect_to_next_step
      else
        render :edit
      end
    end

    def go
      session[:allow_access_backend] = true
      redirect_to backend_root_path
    end

    private

      def new_welcome
        Hajimari::Welcome.new(permitted_params.merge(user: current_user))
      end

      def permitted_params
        params.require(:hajimari_welcome)
              .permit(
                # Company
                :siren_number,
                # Preferences
                :country,
                :language,
              )
      end
  end
end
