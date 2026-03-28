# frozen_string_literal: true

module Hajimari
  class Engine < ::Rails::Engine
    # Ugly way to intercept a request and redirect to first run.
    # TODO: find a way to use a middleware for this
    config.to_prepare do
      Backend::BaseController.before_action :first_run_or_backend
      Backend::BaseController.send(:define_method, :first_run_or_backend) do
        # If
        #  - no first run
        #  - not hajimari
        #  - access to backend not allowed
        #  - request get
        # THEN redirect to hajimari
        if !Preference.get('first_run.executed', false, :boolean).value &&
             !(%w[master_variants master_productions hajimari].any?{ |controller|  params[:controller].include?(controller)}) &&
             !session[:allow_access_backend] && request.get? &&
            !(Hajimari::Saassy.locked? || Hajimari::Saassy.trial_expired?)
          redirect_to hajimari_path
        end
      end
    end

    initializer 'ekylibre_ekyviti.assets' do |_app|
      config.assets.precompile += %w[*.svg]
    end

    initializer :hajimari_import_javascripts do
      tmp_file = Rails.root.join('tmp', 'plugins', 'javascript-addons', 'plugins.js.coffee')
      tmp_file.open('a') do |f|
        %w[hajimari_application].each do |import|
          f.puts("#= require #{import}")
        end
      end
    end

    initializer :hajimari_ekyviti_import_stylesheets do
      tmp_file = Rails.root.join('tmp', 'plugins', 'theme-addons', 'themes', 'tekyla', 'plugins.scss')
      tmp_file.open('a') do |f|
        %w[variables main activities actionmenu flex-tools forms].each do |import|
          f.puts("@import \"hajimari/tekyla/#{import}\";")
        end
        f.puts('@import "all";')
      end
    end
  end
end
