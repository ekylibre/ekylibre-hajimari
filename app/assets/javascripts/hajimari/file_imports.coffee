((E, $) ->
  'use strict'

  $(document).ready ->

    $(".file-uploader").on 'submit', 'form', (e) ->
      $el = $(e.delegateTarget).find(".spinner-loading")
      $el.css 'visibility', 'visible'

    $(document).on 'ajax:success', '.file-remove', (e) ->
      $(e.currentTarget).closest('.file-slice').slideUp ->
        $(this).remove()
      false

    $(document).on 'change', 'form#telepac.file-uploader input[type="file"]', (event) ->
      $(this).closest('form').submit()

  return false

) ekylibre, jQuery
