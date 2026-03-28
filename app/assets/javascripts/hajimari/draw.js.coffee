((E, $) ->
  'use strict'

  $(document).ready ->

    $el = $('input.hajimari_step_form[data-map-editor]')

    updateMap = () ->
      if $el.is(':ui-mapeditor')
        newShapes = JSON.parse $el.val()

        data =
          shape: JSON.stringify newShapes
          attributes: $el.data('attributes')

        if newShapes

          $.ajax
            url: $el.data('compute-url')
            method: 'POST'
            data: data
            error: (request, status, error) ->
              false
            success: (data) ->
              true


    $el.on 'mapeditor:loaded', ->

      cap_geojson = $el.data('cap-geojson')
      geojson = $el.data('firstrun-geojson')

      companyCentroid = $el.data('default-center')

      $el.mapeditor 'show', cap_geojson if cap_geojson? and Object.keys(cap_geojson).length
      $el.mapeditor 'edit', geojson if geojson? and Object.keys(geojson).length
      $el.mapeditor 'view', 'show' if cap_geojson? and Object.keys(cap_geojson).length
      $el.mapeditor 'view', 'edit' if geojson? and Object.keys(geojson).length


      if companyCentroid?
        $el.mapeditor 'view', { center: companyCentroid }


      updateMap()

    $el.on 'mapchange', =>
      updateMap()

    $el.on 'mapeditor:feature_add', (e, shape) ->

      $el.mapeditoractionmenu 'insert', shape

    $el.on 'mapeditor:feature_update', (e, shape) ->
      $el.mapeditoractionmenu 'update', shape
      $el.mapeditor 'update'

    $el.on 'mapeditoractionmenu:feature_select', (e, shape) ->
      layer = $el.mapeditor 'findLayer', $(shape).data('internal-id')
      $el.mapeditor 'navigateToLayer', layer unless layer is undefined

    $el.on 'mapeditor:feature_delete', (e, shape) ->
      $el.mapeditoractionmenu 'removeFromGeoJSON', shape

    $el.on 'mapeditoractionmenu:feature_update', (e, shape, attribute, type) ->
      if type == 'level'
        $el.mapeditor 'updateFeature', $(shape).data('internal-id'), 'level', attribute

      if type == 'storage zone container'
        $el.mapeditor 'updateFeature', $(shape).data('internal-id'), 'storage_zone_container', attribute

      $el.mapeditor 'update'


    $el.on 'mapeditoractionmenu:feature_remove', (e, shape) ->

      $('#delete-shape').data('shape', shape)

      $('#delete-shape').on 'show.bs.modal', (e) ->
        shape = $(this).data('shape')
        layer = $el.mapeditor 'findLayer', $(shape).data('internal-id')
        $el.mapeditor 'navigateToLayer', layer if layer?

        $(e.currentTarget).on 'click', "*[data-action='delete']", () ->
          $el.mapeditor 'removeLayer', layer unless layer is undefined
          $el.mapeditoractionmenu 'remove', shape

          $el.mapeditor 'update'

          $('#delete-shape').modal('hide')

      $('#delete-shape').modal('show')


  return false

) ekylibre, jQuery
