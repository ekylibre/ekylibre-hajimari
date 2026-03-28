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
  class CompanyInformationsController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      manifest = Manifest.load_with_defaults
      manifest.fetch(:company, {})[:name] ||= request.host.split(/\./).first.humanize
      @company_information = Hajimari::CompanyInformation.from_manifest(manifest, current_user)

      pref = Hajimari.proposed_preference
      pref.value = true
      pref.save!

      manifest.write
    end

    def update
      @company_information = new_company_information
      if @company_information.save
        if @company_information.in_france?
          redirect_to_next_step
        else
          return redirect_to_step(:activities)
        end
      else
        render :edit
      end
    end

    def go
      session[:allow_access_backend] = true
      redirect_to backend_root_path
    end

    private

      def new_company_information
        Hajimari::CompanyInformation.new(permitted_params.merge(user: current_user))
      end

      def permitted_params
        params.require(:hajimari_company_information)
              .permit(
                # Company
                :address,
                :city,
                :company_creation_date,
                :company_first_financial_year_ends_on,
                :company_name,
                :phone_number,
                :siret_number,
                :vat_number,
                :activity_code,
                # Preferences
                :account_number_digits,
                :accounting_system,
                :country,
                :currency,
                :language,
                :fiscal_position,
              )
      end
  end
end
