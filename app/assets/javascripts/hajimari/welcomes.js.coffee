((E, $) ->
  'use strict'

  handleSiretRequiredVisibility = =>
    $siretRequired = $('.welcome-siret').closest('.control-group').find('abbr')

    if $('.welcome-country').val() == 'fr'
      $siretRequired.show()
    else
      $siretRequired.hide()

  $(document).ready ->
    handleSiretRequiredVisibility()
    $('.welcome-country').change => handleSiretRequiredVisibility()

) ekylibre, jQuery
