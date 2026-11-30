# frozen_string_literal: true

# JavaScript modules of the wizard, imported by the hajimari layout
# (hajimari/application imports the others)
pin_all_from Hajimari::Engine.root.join('app', 'assets', 'javascripts', 'hajimari'), under: 'hajimari', to: 'hajimari'
