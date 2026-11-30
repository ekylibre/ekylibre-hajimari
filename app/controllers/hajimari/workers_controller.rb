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
  class WorkersController < Hajimari::StepController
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
      load_settings
      if params[:worker].present?
        worker = ::Hajimari::Worker.new(params.require(:worker).permit(*%i[first_name last_name type contract]).to_h)
        if worker.valid?
          @workers.unshift(worker)
          import = find_import(:ekylibre_workers_json)
          import.data = @workers.to_json
        end
      end

      respond_to do |format|
        format.turbo_stream
      end
    end

    def destroy
      load_settings
      if params[:id].present?
        @workers = @workers.reject { |k| k.id == params[:id] }
        import = find_import(:ekylibre_workers_json)
        if @workers.empty?
          import.destroy
        else
          import.data = @workers.to_json
        end
      end
      respond_to do |format|
        format.turbo_stream { render 'compute' }
      end
    end

    protected

      def load_settings
        manifest = Hajimari.load_manifest

        @workers = []
        import = find_import(:ekylibre_workers_json)
        if import.exist?
          @workers = import.read_json.collect do |worker|
            ::Hajimari::Worker.new(worker)
          end
        end

        # give worker from nomenclature of variant = Onoma::ProductNatureVariant
        worker_nomen = MasterVariant.of_families(:worker).map do |variant|
          [Hajimari.lexicon_label(variant, I18n.locale), variant.reference_name]
        end
        contracts_nomen = MasterDoerContract.all.map do |contract|
          [Hajimari.lexicon_label(contract, I18n.locale), contract.reference_name]
        end
        @contracts = contracts_nomen.sort_by { |(name, _)| name.parameterize }
        @types = worker_nomen.sort_by { |(name, _)| name.parameterize }

        manifest
      end
  end
end
