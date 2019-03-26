((E, $) ->
  'use strict'

  $(document).ready ->
    $('#company_born_at').datepicker
      dateFormat: "yy-mm-dd"

  handleSiretRequiredVisibility = =>
    $siretRequired = $('.control-group.hajimari_welcome_siret_number').find('abbr')

    if $('.welcome-country').val() in ["fr", "gf", "gp", "mq", "re", "yt"]
      $siretRequired.show()
    else
      $siretRequired.hide()

  $(document).ready ->
    handleSiretRequiredVisibility()
    $('.welcome-country').change => handleSiretRequiredVisibility()

) ekylibre, jQuery
