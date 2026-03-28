((E, $) ->
  'use strict'

  $(document).on "selector:change", "input[name='activity[variety]']", ()->
    $("[name='activity[name]']").val $("li[data-item-id='#{$(@).val()}']").data 'item-label'
    false

  $(document).ready ->
    $('.form__list-container--first-run').toggle !!$('.form__list-container--first-run tbody tr').length

  false

) ekylibre, jQuery
