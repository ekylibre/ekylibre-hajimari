module Hajimari
  class Engine < ::Rails::Engine

    initializer "hajimari.assets.precompile" do |app|
      Ekylibre::Extension.insert_js_file('hajimari')
      Ekylibre::Extension.insert_css_file('hajimari')
    end

    initializer :i18n do |app|
      app.config.i18n.load_path += Dir[Hajimari::Engine.root.join('config', 'locales', '*.yml')]
    end

    initializer :subscriptions do |app|
      Ekylibre::Hook.subscribe :after_sign_in, -> (resource) { @new_after_sign_in_path = Hajimari.after_login_path(resource) }
    end
  end
end
