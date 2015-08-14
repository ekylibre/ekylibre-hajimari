((E, $) ->
  'use strict'

  $(document).ready ->

    $(document).on 'click', '*[data-action="request_zone_levels"]', () ->
      $form = $(@).closest('form')

      $('#request-zone-levels').on 'show.bs.modal', (e) ->

        $(e.currentTarget).on 'click', "*[data-action='submit']", () =>
          min = $(e.currentTarget).find('select#min_level').val()
          max = $(e.currentTarget).find('select#max_level').val()

          if min <= max
            $form.find('input#min_level').val min
            $form.find('input#max_level').val max
            $form.submit()

          $(@).modal('hide')


      $('#request-zone-levels').modal('show')
      false

  return false

) ekylibre, jQuery
