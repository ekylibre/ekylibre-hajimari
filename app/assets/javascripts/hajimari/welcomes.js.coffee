((E, $) ->
  'use strict'

  handleSiretVisibility = =>
    $siretField = $('.control-group.hajimari_welcome_siret_number')

    if $('.welcome-country').val() in ["fr", "gf", "gp", "mq", "re", "yt"]
      $siretField.show()
    else
      $siretField.hide()

  $(document).ready ->
    $('#company_born_at').datepicker
      dateFormat: "yy-mm-dd"

    handleSiretVisibility()
    $('.welcome-country').change => handleSiretVisibility()


) ekylibre, jQuery
