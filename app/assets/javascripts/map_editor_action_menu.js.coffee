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
      html += "<div class='actions'>"

      if this.options.multiLevels?
        html += "<select data-action='change_level'>"

        for level in [parseInt(this.options.multiLevels.minLevel)..parseInt(this.options.multiLevels.maxLevel)]
          selected = ""

          if level == parseInt(properties.level)
            selected = "selected"

          html += "<option value='#{level}' #{selected}>#{level}</option>"

        html += "</select>"


      if properties.removable? and properties.removable == true
        html += "<button class='close' data-action='delete'>&times;</button>"
      html += "</div>"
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

        $render.on 'change', '*[data-action="change_level"]', (e) =>
          e.preventDefault()
          feature = $(e.currentTarget).closest('*[data-internal-id]')
          level = $(e.currentTarget).val()
          $(@element).trigger('mapeditoractionmenu:feature_update',[feature,level])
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

    removeFromGeoJSON: (geojson) ->
      if geojson.properties?
        $element = @$menu.find("div[data-internal-id='#{geojson.properties.internal_id}']")
        this.remove($element)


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
