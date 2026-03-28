(function(E, $) {
  E.SelectableRegisteredLayerMap = class SelectableRegisteredLayerMap extends E.Map {
    constructor(el, options) {
      super(el, options);
      this.registeredLayer = { ...options.registeredLayer };
    }

    displayRegisteredResources() {
      let url
      E.map.backupSelectedIds = $(".map").data("selected-ids") || [];
      if (this._cropZonesLoading) return false;

      this._cartography.map.on("moveend", this.displayRegisteredResources, this);

      if (
        this.getZoom() < this.registeredLayer.zoomLevel &&
        this._cartography.getOverlay(this.registeredLayer.name)
      ) {
        const cropZonesLayer = this._cartography.getFeatureGroup({
          name: this.registeredLayer.name,
        });
        const ref1 = cropZonesLayer.getLayers();
        for (let j = 0, len1 = ref1.length; j < len1; j++) {
          const layer = ref1[j];
          layer.selected = false;
        }
        this._cartography.removeOverlay(this.registeredLayer.name);
      }

      if (this.getZoom() >= this.registeredLayer.zoomLevel) {
        const selectedIds = $(".map").data("selected-ids") || [];
        const selectedIdsParams =
          selectedIds && selectedIds.length > 0
            ? `&selected_ids=${selectedIds}`
            : "";

        url =
          this.registeredLayer.url +
          ("?bounding_box=" + this.boundingBox()) +
          selectedIdsParams;
      }

      this.asyncLoading(url, this._onAsyncLoadingSuccess, 'cropZones');
    }

    hideRegisteredResources(){
      this._cartography.map.off("moveend", this.displayRegisteredResources, this);

      if (!!this._cartography.getOverlay(this.registeredLayer.name)) {
        this._cartography.map.off("moveend", this.displayRegisteredResources, this);
        const cropZonesLayer = this._cartography.getFeatureGroup({
          name: this.registeredLayer.name,
        });
        const ref = cropZonesLayer.getLayers();
        for (let i = 0, len = ref.length; i < len; i++) {
          const layer = ref[i];
          layer.selected = false;
        }
        this._cartography.removeOverlay(this.registeredLayer.name);
      }
    }


    _registeredSerie(data) {
      const serie = {[this.registeredLayer.name]:data}
      return [
        serie,
        [
          {
            name: this.registeredLayer.name,
            label: this.registeredLayer.label,
            type: "simple",
            index: true,
            serie: this.registeredLayer.name,
            onEachFeature: E.hajimari.selectableRegisteredFeature,
            style: this._registeredStyle,
          },
        ],
      ];
    }

    _onAsyncLoadingSuccess(data) {
      this._cartography.addOverlay(this._registeredSerie(data));
    }

    _registeredStyle(feature) {
      const color = feature.properties.intersected ? "#FF9D00" : "#1195F5";
      return {
        color: color,
        fillOpacity: 0,
        opacity: 1,
        dashArray: "6, 6",
        fill: false,
      };
    }
  };
})(ekylibre, jQuery);
