((E, $) ->
  'use strict'

  $(document).ready ->

    $(".file-uploader").on 'submit', 'form', (e) ->
      $el = $(e.delegateTarget).find(".spinner-loading")
      $el.css 'visibility', 'visible'

    $(".file-burger").on 'ajax:success', 'form', (e) ->
      $(e.currentTarget).closest('.file-slice').slideUp().remove()
      false


  return false

) ekylibre, jQuery
