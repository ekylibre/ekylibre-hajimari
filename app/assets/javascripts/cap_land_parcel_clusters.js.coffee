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

    $el.on 'mapeditor:loaded', ->

      #tmp
      $('.map').css 'float', 'left'

      cap_geojson = $el.data('cap-geojson')
      geojson = $el.data('firstrun-geojson')

#      $el.mapeditor 'show', cap_geojson
#      $el.mapeditor 'edit', geojson
      $el.mapeditor 'edit', cap_geojson
      $el.mapeditor 'view', 'edit'
#      $el.mapeditor 'view', 'show'

    $el.on 'mapchange', '*[data-map-editor]', ->
      updateMap $(this)

    $el.on 'mapeditor:feature_add', (e, shape) ->
      $el.mapeditoractionmenu 'insert', shape

    $el.on 'mapeditor:feature_update', (e, shape) ->
      $el.mapeditoractionmenu 'update', shape

    $el.on 'mapeditoractionmenu:feature_select', (e, shape) ->
      layer = $el.mapeditor 'findLayer', $(shape).data('internal-id')
      $el.mapeditor 'navigateToLayer', layer unless layer is undefined

    $el.on 'mapeditoractionmenu:feature_remove', (e, shape) ->

      $('#delete-shape').on 'show.bs.modal', (e) ->
        $(e.currentTarget).on 'click', "*[data-action='delete']", () ->
          layer = $el.mapeditor 'findLayer', $(shape).data('internal-id')
          $el.mapeditor 'removeLayer', layer unless layer is undefined
          $el.mapeditoractionmenu 'remove', shape

          $('#delete-shape').modal('hide')


      $('#delete-shape').modal('show')


  return false

) ekylibre, jQuery
