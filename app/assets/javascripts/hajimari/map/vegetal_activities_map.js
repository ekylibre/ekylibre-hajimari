// Map of the vegetal activities step: land parcels selectable (and
// splittable) once the activity form is filled
import { Map, registerMapType } from 'hajimari/cartography_map';
import { HajimariEvents, listen } from 'hajimari/events';
import { landParcelsOnEachFeature } from 'hajimari/map/on_each_features/land_parcels';

export class VegetalActivitiesMap extends Map {
    constructor(el, options = {}) {
        const landParcelsLayer = (options.layers || []).find((layer) => layer.reference === 'landParcels');
        if (landParcelsLayer) landParcelsLayer.onEachFeature = landParcelsOnEachFeature;
        super(el, options);
        this.landParcelsFeatureGroup = this.getFeatureGroup({ name: 'land_parcels' });
        this.landParcelsFeatureGroup.remove();
        this.addHooks();
    }

    addHooks() {
        listen(HajimariEvents.splitForm.success, ({ response }) => {
            const oldUuid = response.oldLandParcelId;
            const landParcelsLayerGroup = this._cartography.getFeatureGroup({ name: 'land_parcels' });
            const layerToRemove = landParcelsLayerGroup
                .getLayers()
                .find((landParcelLayer) => landParcelLayer.feature.properties.uuid === oldUuid);
            if (layerToRemove) landParcelsLayerGroup.removeLayer(layerToRemove);
            response.newLandParcels.forEach((newLandParcel) => landParcelsLayerGroup.addData(newLandParcel));
            this.removeControl('shape_cut');
        });
    }
}

registerMapType('VegetalActivities', VegetalActivitiesMap);
