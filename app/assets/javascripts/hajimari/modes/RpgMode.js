(function (E, $) {
  E.hajimari.RpgMode = class RpgMode {
    _onSelect(_e, resource) {
      const selectedIds = $(".map").data("selected-ids") || [];

      const referenceId =
        resource.referenceId || resource.shape.properties.referenceId;

      if (selectedIds.indexOf(referenceId) === -1) {
        selectedIds.push(referenceId);
        $(".map").data("selected-ids", selectedIds);
      }
      E.map.displayRegisteredResources();
    }

    _onUnselect(_e, resource) {
      const selectedIds = $(".map").data("selected-ids") || [];

      const referenceId = resource.referenceId;
      if (selectedIds.indexOf(referenceId) != -1) {
        const selectedIdsFiltered = [
          ...selectedIds.filter((id) => id != referenceId),
        ];
        $(".map").data("selected-ids", selectedIdsFiltered);
      }
      E.map.displayRegisteredResources();
    }

    enable() {
      const map = E.map.getMap();
      const zoomNotice = document.querySelector(".zoom-notice");

      map.on(
        "zoomend",
        function () {
          const zoomLevel = map.getZoom();
          if (zoomLevel >= E.map.registeredLayer.zoomLevel) {
            zoomNotice.style.display = "none";
          } else {
            zoomNotice.style.display = "block";
          }
        }
      );
      $(document).on(E.Events.Map.new.complete, this._onSelect);
      $(document).on(E.Events.Map.new.cancel, this._onUnselect);
      E.map.displayRegisteredResources();
      return this;
    }

    disable() {
      if (E.map._cropZonesLoading) {
        setTimeout(() => this.disable(), 100);
      }
      E.map.hideRegisteredResources();
      $(document).off(E.Events.Map.new.complete, this._onSelect);
      $(document).off(E.Events.Map.new.cancel, this._onUnselect);
    }
  }
})(ekylibre, jQuery);
