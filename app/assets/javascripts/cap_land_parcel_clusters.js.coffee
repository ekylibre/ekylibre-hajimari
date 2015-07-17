((E, $) ->
  'use strict'

  $(document).ready ->
#    geojson = {"type":"MultiPolygon","coordinates":[[[[-0.794615923168251,45.8245110615351],[-0.796745301297287,45.8241278199603],[-0.7969981861949,45.8244993802596],[-0.797381791778223,45.8251189620263],[-0.797725959291237,45.8255147119002],[-0.798005296749384,45.82588446069],[-0.79807126407617,45.8261353553017],[-0.797969241518434,45.8263899559536],[-0.797762044670599,45.8265844564199],[-0.797307204069654,45.8267591250923],[-0.796860387303264,45.8268169716943],[-0.796756719854117,45.8268105874591],[-0.796646985685123,45.826462942571],[-0.796658061475265,45.8262191740923],[-0.796477774844415,45.8257476158095],[-0.795355047350702,45.8259315435604],[-0.794615923168251,45.8245110615351]]]]}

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
      geojson = $el.data('saved-geojson')

      $el.mapeditor 'edit', geojson
      $el.mapeditor 'show', geojson
      $el.mapeditor 'view', 'edit'

    $(document).on 'mapchange', '*[data-map-editor]', ->
      updateMap $(this)



  return false

) ekylibre, jQuery
