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

class Backend::Hajimari::FileImportsController < Backend::Hajimari::StepController

  def show
    redirect_to action: :edit
  end

  def edit
    manifest = load_settings
  end

  def update
    redirect_to_next_step
  end

  def go_back
    redirect_to_previous_step
  end

  def delete
    manifest = load_settings
    file_delete = false

    unless params[:id].blank?
      index = manifest[:files].try(:[], :manual).try(:[], params[:id].to_sym)

      unless index.blank?
        manifest[:files][:manual].except!(params[:id].to_sym)
        File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)

        FileUtils.remove_dir Hajimari.manual_imports_dir.join(params[:id])

        file_delete = true
      end
    end
    respond_to do |format|
      if file_delete
        format.json { render json: {status: 'OK'}, status: 201 }
      else
        format.json { render json: {error: 'Failed to delete'}, status: 500 }
      end
    end
  end

  def upload
    @import_file = {}
    import_file = {}

    if remotipart_submitted?
      uploaded = params[:file]
      nature = params[:nature]

      unless uploaded.blank? or nature.blank?

        key = Time.now.to_i.to_s + Time.now.usec.to_s
        path = Hajimari.manual_imports_dir.join(key)

        FileUtils.mkdir_p path

        if IO.copy_stream(uploaded.tempfile, path.join(uploaded.original_filename))

          import_file[key.to_sym] = { file: path.join(uploaded.original_filename).relative_path_from(Hajimari.root).to_s, nature: nature }

          manifest = load_settings

          manifest[:files][:manual] ||= {}
          manifest[:files][:manual].deep_merge!(import_file)

          File.write(Hajimari.manifest_file, manifest.deep_stringify_keys.to_yaml)

          @import_file[key.to_sym] = { file: uploaded.original_filename, nature: nature }
        end


      end

    end
    respond_to do |format|
      format.js
    end
  end

  protected

  def load_settings
    manifest = {}
    if Hajimari.manifest_file.exist?
      manifest = YAML.load_file(Hajimari.manifest_file).deep_symbolize_keys
    else
      FileUtils.mkdir_p Hajimari.manifest_file.dirname
    end

    manifest[:files] ||= {}
    manifest[:files][:manual] ||= {}
    @files = manifest.deep_symbolize_keys!.try(:[], :files).try(:[], :manual)
    @files.each_key do |k|
      @files[k].inject(@files[k]){|h, (k, v)| h[:file] = Pathname(Hajimari.root.join(h[:file])).basename.to_s; h}
    end
    @natures = Nomen::ExchangeNature.list.collect { |item| [item.human_name, item.name] }

    return manifest
  end

end
