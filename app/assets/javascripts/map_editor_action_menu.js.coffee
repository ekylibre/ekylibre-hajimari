(($) ->
  "use strict"

  $.widget "ui.mapeditoractionmenu",
    options:
      box:
        height: 400
        width: null

    _create: ->

      $.extend(true, this.options, this.element.data("actionmenu"))

      this.$menuElement = $("<div>", class: "panel panel-default action-menu")
      .insertAfter(this.element)

#      $panelBody = $('<div>', class: "panel-body")
#      $(this.$menuElement).append $panelBody

      this.$menu = $('<ul>', class: "list-group")

      this.$menuElement.append this.$menu

      widget = this

      this._resize()


      widget.element.trigger "mapeditoractionmenu:loaded"


    insert: (geojson) ->
      if geojson.properties?
        $element = $("<li class='list-group-item' data-internal-id='#{geojson.properties.internal_id}'>#{geojson.properties.name || geojson.properties.id}</li>")
        this.$menu.append $element

        $element.on 'click', () ->
          $(document).trigger('mapeditoractionmenu:feature_select',this)



    _destroy: ->
      this.menuElement.remove()


    _resize: ->
      if this.options.box?
        if this.options.box.height?
          this.$menuElement.height this.options.box.height
        if this.options.box.width?
          this.$menuElement.width this.options.box.width
        this._trigger "resize"



  $(document).ready ->
    $("input[data-map-editor]").each ->
      $(this).mapeditoractionmenu()

) jQuery
