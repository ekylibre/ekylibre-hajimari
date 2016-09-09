((E, $) ->
  'use strict'

  $(document).on "selector:change", "input[name='activity[variety]']", ()->
    $("[name='activity[name]']").val $("li[data-item-id='#{$(@).val()}']").data 'item-label'
    false

  false

) ekylibre, jQuery
