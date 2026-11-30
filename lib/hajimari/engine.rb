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
           %w[master_variants master_productions hajimari].none? { |controller| params[:controller].include?(controller) } &&
           !session[:allow_access_backend] && request.get? &&
           !(Hajimari::Saassy.locked? || Hajimari::Saassy.trial_expired?)
          redirect_to hajimari_path
        end
      end
    end

    # JavaScript modules of the wizard (app/assets/javascripts/hajimari),
    # pinned under "hajimari/" and imported by the hajimari layout only
    initializer 'hajimari.importmap', before: 'importmap' do |app|
      app.config.importmap.paths << root.join('config', 'importmap.rb') if app.config.respond_to?(:importmap)
    end

    # Stylesheets: added to the tekyla theme addons (Dart Sass build) with the
    # core extension API, the engine stylesheets being in the Sass load path
    config.after_initialize do |app|
      stylesheets = root.join('app', 'assets', 'stylesheets').to_s
      app.config.dartsass.build_options |= ["--load-path=#{stylesheets}"] if app.config.respond_to?(:dartsass)

      %w[variables main activities actionmenu flex-tools forms].each do |name|
        Ekylibre::Extension.insert_css_file("hajimari/tekyla/#{name}", themes: 'tekyla')
      end
      Ekylibre::Extension.insert_css_file('hajimari/all', themes: 'tekyla')
    end
  end
end
