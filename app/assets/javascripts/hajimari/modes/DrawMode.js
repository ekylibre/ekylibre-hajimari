(function (E, $) {
    E.hajimari.DrawMode = class DrawMode {
    _editShape(_e, resource) {
      E.map.edit(resource.uuid, "edition");
    }

    enable() {
      E.map.addControl("shape_draw");
      E.map._cartography.controls.get("shape_draw").getControl().enable();

      $(document).on(E.Events.Map.new.complete, this._editShape);

      return this;
    }

    disable() {
      if (!!E.map._cartography.controls.get("shape_draw")) {
        E.map._cartography.controls.get("shape_draw").getControl().disable();
        E.map.removeControl("shape_draw");
      }
      $(document).off(E.Events.Map.new.complete, this._editShape);
    }
  }
})(ekylibre, jQuery);
