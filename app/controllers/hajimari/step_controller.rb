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
  class StepController < Hajimari::BaseController
    # Welcome must be always the first, Validation must be always the last.
    STEPS = %i[welcomes company_informations telepac_files cultivable_zones vegetal_activities activities
               buildings building_divisions workers equipments
               validations configurations].freeze # :telepac_files, :storages, :cap_land_parcel_clusters, :cap_land_parcels,

    FRANCE_WITH_DOM = %i[fr gf gp mq re yt].freeze

    helper_method :first_step_path, :next_step_path, :previous_step_path,
                  :steps, :current_step_index, :human_step_name

    before_action :save_current_step, on: %i[edit show index]

    class << self
      def imports
        @imports ||= {}
      end

      attr_writer :imports

      def inherited(subclass)
        subclass.imports = imports
      end

      def has_import(name, options = {})
        imports[name] = options
      end
    end

    protected

      def steps
        STEPS
      end

      def current_step
        controller_name.to_sym
      end

      def current_step_index
        step = current_step
        index = steps.find_index(step)
        raise "Unable to determine next step from #{step}" unless index

        index
      end

      def human_step_name(step = nil)
        step ||= current_step
        default = [
            "actions.hajimari/#{step}.edit".to_sym,
            "actions.hajimari/#{step}.show".to_sym,
            "actions.hajimari/#{step}.index".to_sym,
            "labels.#{step}".to_sym,
            step.to_s.humanize
        ]
        "labels.#{step}_step".t(default: default)
      end

      def save_current_step
        preference = Hajimari.current_step_preference
        preference.value = current_step
        preference.save!
      end

      # nature is assumed to be the default name
      def find_import(nature = :ekylibre_backup, name = nil)
        name ||= nature
        Hajimari::Import.find_or_initialize(name.to_s.gsub(%r{[^\w/\.]+}, '_'), nature, name: name)
      end

      def read_geojson(nature)
        import = find_import(nature)
        import.read_geojson
      end

      def write_geojson(nature, data)
        import = find_import(nature)
        import.data = data
      end

      def first_step_path
        { controller: steps.first, action: :show }
      end

      def next_step_path
        { controller: steps[current_step_index + 1], action: :show }
      end

      def redirect_to_next_step
        redirect_to next_step_path
      end

      def previous_step_path
        { controller: steps[current_step_index - 1], action: :show }
      end

      def redirect_to_previous_step
        redirect_to previous_step_path
      end

      def redirect_to_step(step)
        redirect_to({ controller: step.to_sym, action: :show })
      end

      # @deprecated
      def load_manifest
        ActiveSupport::Deprecation.warn('Use Manifest.load')
        Hajimari.load_manifest
      end

      # @deprecated
      def load_manifest_with_defaults
        { preferences: { country: 'fr', language: 'fra', currency: 'EUR' } }.deep_merge(load_manifest)
      end

      # @deprecated
      def write_manifest(hash = {})
        ActiveSupport::Deprecation.warn('Use Manifest::write')
        Hajimari.write_manifest(hash)
      end
  end
end
