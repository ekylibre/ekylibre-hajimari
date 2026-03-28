(function(E) {
  E.VegetalActivitiesMap = class VegetalActivitiesMap extends E.Map {
    constructor(el, options) {
      if (options == null) {
        options = {};
      }
      options.layers.find(
        (layer) => layer.reference == "landParcels"
      ).onEachFeature = E.hajimari.landParcelsOnEachFeature;
      super(el, options);
      this.landParcelsFeatureGroup = this.getFeatureGroup({ name: "land_parcels" })
      this.landParcelsFeatureGroup.remove();
      this.addHooks();
    }

    addHooks() {
      $(document).on(E.Events.Hajimari.splitForm.success, (_e, args) => {
        const oldUuid = args.response.oldLandParcelId;
        const newLandParcels = args.response.newLandParcels;
        const landParcelsLayerGroup = this._cartography.getFeatureGroup({
          name: "land_parcels",
        });
        const layerToRemove = landParcelsLayerGroup
          .getLayers()
          .find((landParcelLayer) => landParcelLayer.feature.properties.uuid == oldUuid);
        landParcelsLayerGroup.removeLayer(layerToRemove);
        newLandParcels.forEach((newLandParcel) =>
          landParcelsLayerGroup.addData(newLandParcel)
        );
        this.removeControl("shape_cut");
      });
    }
  };
})(ekylibre);
