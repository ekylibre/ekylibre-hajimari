(($) ->
  "use strict"

  $.widget "ui.mapeditoractionmenu",
    options:
      box:
        height: 400
        width: null
      defaultLabel: 'Sans nom'

    _create: ->

      $.extend(true, @options, @element.data("actionmenu"))

      @$menu = $('<div>', class: "action-menu").insertAfter(@element)

      widget = this

      @_resize()

      widget.element.trigger "mapeditoractionmenu:loaded"

    template: (properties) ->
      html = "<div class='item' data-internal-id='#{properties.internal_id}'>"
      html += "<div class='label'>#{properties.name || properties.id || @options.defaultLabel }</div>"
      html += "<div class='actions'><button class='close' data-action='delete'>&times;</button></div>"
      html += "</div>"
      $(html)

    insert: (geojson) ->
      if geojson.properties?
        $render = @template(geojson.properties)
        @$menu.append $render

        $render.on 'click', (e) =>
          $(@element).trigger('mapeditoractionmenu:feature_select',e.currentTarget)

        $render.on 'click', '*[data-action="delete"]', (e) =>
          e.preventDefault()
          feature = $(e.currentTarget).closest('*[data-internal-id]')
          $(@element).trigger('mapeditoractionmenu:feature_remove',feature)
          false

    update: (geojson) ->
      if geojson.properties?
        $element = @$menu.find("div[data-internal-id='#{geojson.properties.internal_id}']")
        if $element
          $render = @template(geojson.properties)
          $element.html($render.html())

          $element.addClass 'updated'
          setTimeout(() ->
            $element.removeClass 'updated'
          ,1000)

    remove: (element) ->
      $el = $(element)
      if $el
        $el.addClass 'removed'
        setTimeout(() ->
          $el.removeClass 'removed'
          $el.fadeIn()
          $el.remove()
        ,1000)


    _destroy: ->
      @$menu.remove()


    _resize: ->
      if @options.box?
        if @options.box.height?
          @$menu.height @options.box.height
        if @options.box.width?
          @$menu.width @options.box.width
        @_trigger "resize"



  $(document).ready ->
    $("input[data-actionmenu]").each ->
      $(this).mapeditoractionmenu()

) jQuery
