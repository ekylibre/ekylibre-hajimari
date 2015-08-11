(($) ->
  "use strict"

  $.widget "ui.mapeditoractionmenu",
    options:
      box:
        height: 400
        width: null

    _create: ->

      $.extend(true, @options, @element.data("actionmenu"))

      @$menuElement = $("<div>", class: "panel panel-default action-menu")
      .insertAfter(@element)

      @$menu = $('<ul>', class: "list-group")

      @$menuElement.append @$menu

      widget = this

      @_resize()

      widget.element.trigger "mapeditoractionmenu:loaded"

    template: (properties) ->
      $("<li class='list-group-item' data-internal-id='#{properties.internal_id}'>#{properties.name || properties.id}</li>")

    insert: (geojson) ->
      if geojson.properties?
        $render = @template(geojson.properties)
        @$menu.append $render

        $render.on 'click', () ->
          $(document).trigger('mapeditoractionmenu:feature_select',this)

    update: (geojson) ->
      if geojson.properties?
          $element = @$menu.find("li[data-internal-id='#{geojson.properties.internal_id}']")
          if $element
            $render = @template(geojson.properties)
            $element.html($render.html())

            $element.addClass 'updated'
            setTimeout(() ->
              $element.removeClass 'updated'
            ,1000)


    _destroy: ->
      @menuElement.remove()


    _resize: ->
      if @options.box?
        if @options.box.height?
          @$menuElement.height @options.box.height
        if @options.box.width?
          @$menuElement.width @options.box.width
        @_trigger "resize"



  $(document).ready ->
    $("input[data-map-editor]").each ->
      $(this).mapeditoractionmenu()

) jQuery
