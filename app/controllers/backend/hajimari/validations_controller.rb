# encoding: utf-8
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

class Backend::Hajimari::ValidationsController < Backend::Hajimari::StepController

  def show
    write_catalog

    checker = check_manifest

    steps = get_steps - [:validations]

    @checker = []

    steps.each do |step|
      @checker << {label: "actions.backend/hajimari/#{step.to_s}.edit".t, checked: checker.fetch(step, {}).present?}
    end
  end

  def delete

    FileUtils.remove_dir Hajimari.manual_imports_dir if Hajimari.manual_imports_dir.exist?
    FileUtils.remove_dir Hajimari.hajimari_imports_dir if Hajimari.hajimari_imports_dir.exist?
    File.write(Hajimari.manifest_file, {}.to_yaml)


    redirect_to controller: :global_settings, action: :show
  end

  def check_manifest
    checker = {}

    manifest = YAML.load_file(Hajimari.manifest_file)

    manifest.deep_symbolize_keys!

    checker[:global_settings] = true unless manifest[:country].blank? or manifest[:language].blank?
    checker.merge!(manifest.except(:files))
    checker.merge!(manifest.fetch(:files,{}).fetch(Hajimari.hajimari_imports_dir.relative_path_from(Hajimari.root).to_s.to_sym, {}))
    checker[:building_divisions] = true if manifest.fetch(:files,{}).try(:[], Hajimari.hajimari_imports_dir.relative_path_from(Hajimari.root).to_s.to_sym).try(:[], :buildings)
    checker[:file_imports] = true if manifest.try(:[], :files).try(:[], :manual).try(:present?)
    checker
  end

  def write_catalog

    catalog = {}

    catalog[:cap_imports] = { file: Hajimari.cap_import_file.relative_path_from(Hajimari.root).to_s, nature: 'cap_imports' } if Hajimari.cap_import_file.exist?
    catalog[:cap_land_parcel_clusters] = { file: Hajimari.cap_land_parcel_clusters_file.relative_path_from(Hajimari.root).to_s, nature: 'cap_land_parcel_clusters' } if Hajimari.cap_land_parcel_clusters_file.exist?
    catalog[:cap_land_parcels] = { file: Hajimari.cap_land_parcels_file.relative_path_from(Hajimari.root).to_s, nature: 'cap_land_parcels' } if Hajimari.cap_land_parcels_file.exist?
    catalog[:cultivable_zones] = { file: Hajimari.cultivable_zones_file.relative_path_from(Hajimari.root).to_s, nature: 'cultivable_zones' } if Hajimari.cultivable_zones_file.exist?
    catalog[:buildings] = { file: Hajimari.buildings_file.relative_path_from(Hajimari.root).to_s, nature: 'buildings' } if Hajimari.buildings_file.exist?
    catalog[:storages] = { file: Hajimari.storages_file.relative_path_from(Hajimari.root).to_s, nature: 'storages' } if Hajimari.storages_file.exist?

    manifest = YAML.load_file(Hajimari.manifest_file)

    hash = {}
    hash[Hajimari.hajimari_imports_dir.relative_path_from(Hajimari.root).to_s] = catalog
    manifest.fetch('files', {}).deep_merge!(hash).deep_stringify_keys!

    File.write(Hajimari.manifest_file, manifest.to_yaml)

  end

  def run
    Hajimari::FirstRunJob.perform_later(Hajimari.root.to_s)
  end

end
