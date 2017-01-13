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
  class FileImportsController < Hajimari::StepController
    def show
      redirect_to action: :edit
    end

    def edit
      manifest = load_settings
    end

    def destroy
      manifest = load_settings
      unless params[:id].blank?
        manifest[:imports] ||= {}
        import = manifest[:imports].delete(params[:id].to_sym)
        if import
          Hajimari.write_manifest(manifest)
          FileUtils.rm_rf(Hajimari.imports_dir.join(import[:file]).dirname)
        end
      end
      respond_to do |format|
        format.json { render json: { status: 'OK' }, status: 201 }
      end
    end

    def upload
      if remotipart_submitted?

        file = params[:file]
        # nature = ActiveExchanger::Base.exchangers[params[:nature].to_sym]

        imported_file = Hajimari::Import.find_or_initialize(file.original_filename, params[:nature], options: { name: file.original_filename, manual: true })

        if imported_file.document.save
          imported_file.update_manifest if imported_file.exist?
          @import = imported_file.to_hash
        end

        byebug

        # if imported_file.exist?
          # imported_file.update_manifest
        # end

        # if uploaded && nature
        #   uid = Time.now.to_i.to_s(36) + Time.now.usec.to_s(36) + rand(36**4).to_s(36)
        #   key = "import_#{uid}".to_sym
        #   path = Hajimari.imports_dir.join('manual', uid, uploaded.original_filename)
        #   FileUtils.mkdir_p path.dirname
        #   if IO.copy_stream(uploaded.tempfile, path)
        #     valid = ActiveExchanger::Base.check(nature.exchanger_name, path)
        #     import = {
        #       file: path.relative_path_from(Hajimari.imports_dir).to_s,
        #       nature: nature.exchanger_name.to_s,
        #       additional: true
        #     }
        #     if valid
        #       manifest = load_settings
        #       manifest[:imports] ||= {}
        #       manifest[:imports][key] = import
        #       Hajimari.write_manifest(manifest)
        #       @import = import.merge(key: key)
        #     else
        #       @import = import.merge(key: key, error: :the_file_is_invalid.tl)
        #     end
        #   end
        # end
      end

      respond_to do |format|
        format.js
      end
    end

    def report
      load_settings
      @files.any? ? :ok : :missing
    end

    protected

    def load_settings
      manifest = Hajimari.load_manifest
      manifest[:imports] ||= {}
      @files = manifest[:imports].select do |_k, v|
        v[:additional]
      end
      files = @files.delete_if { |_k, v| !ActiveExchanger::Base.exchangers[v[:nature].to_sym] }
      if @files.keys.count != files.keys.count
        @files = files
        manifest[:imports] = @files
        Hajimari.write_manifest(manifest)
      end
      manifest
    end
  end
end
