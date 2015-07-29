((E, $) ->
  'use strict'

  $(document).ready ->

    $el = $('input[data-map-editor]')

    updateMap = ($handler) ->
      if $handler.is(':ui-mapeditor')
        newShape = $handler.val()

        newShape = JSON.parse newShape

        if newShape and newShape['geometry']

          $.ajax
            url: $handler.data('compute-url')
            method: 'POST'
            data: { shape: JSON.stringify newShape['geometry'] }
            error: (request, status, error) ->
              alert error
              false
            success: (data) ->
              true



    $(document).on 'mapeditor:loaded', '*[data-map-editor]', ->
      cap_geojson = $el.data('cap-geojson')
      geojson = $el.data('firstrun-geojson')

      $el.mapeditor 'show', cap_geojson
      $el.mapeditor 'edit', geojson
      $el.mapeditor 'view', 'edit'
#      $el.mapeditor 'view', 'show'

    $(document).on 'mapchange', '*[data-map-editor]', ->
      updateMap $(this)



  return false

) ekylibre, jQuery
