((E, $) ->
  'use strict'

  $(document).ready ->

    $(".file-uploader").submit (e) ->
      $("#telepac-upload").hide()
      $("#uploading-msg").show()

    $(document).on 'ajax:success', '.file-remove', (e) ->
      $(e.currentTarget).closest('.file-slice').slideUp ->
        $(this).remove()
      false

    $(document).on 'change', 'form#telepac.file-uploader input[type="file"]', (event) ->
      $(this).closest('form').submit()

    $("#change-telepac-btn").click ->
      $(this).hide()
      $("#change-telepac-form").show()

  return false

) ekylibre, jQuery
