// Map of the vegetal activities step: the land parcels without activity are
// selectable once the activity form is filled ("+"/"-" ghost markers or a
// click on the parcel: select:select / select:unselect events) and can be
// cut ("scissors" marker): a line is drawn with Leaflet.draw, the parts are
// computed by the server (split_preview, PostGIS) and given by the
// split:change event to the split form (as the cut of the cvi-map
// controller of ekylibre-viti).
import L from 'leaflet';
import http from 'lib/http';
import { HajimariEvents, MapEvents, emit, listen } from 'hajimari/events';
import { WizardMap, perimeterOf, registerMapType } from 'hajimari/map';
import { ghostIcon } from 'hajimari/map/selectable_registered_layer_map';

const SELECTED_STYLE = { color: '#44b51b', fillColor: '#44b51b', fillOpacity: 0.35, opacity: 1, dashArray: null };
const CUT_STYLE = { color: '#1195f5', fillColor: '#1195f5', fillOpacity: 0.35, opacity: 1 };
const MARKER_GUTTER = 25;

function splitPreviewUrl(id) {
    return `/first-run/land-parcels/${encodeURIComponent(id)}/split_preview`;
}

export class VegetalActivitiesMap extends WizardMap {
    constructor(element, options = {}) {
        super(element, options);
        this.landParcelsFeatureGroup = this.getFeatureGroup({ name: 'land_parcels' });
        this.parcelMarkers = L.layerGroup();
        // The cultivable zones layer shows the same shapes: no double labels
        if (this.groups.cultivable_zones) this.groups.cultivable_zones.hajimariLayer.labels = false;
        this.showLandParcels(false);
        this.map.on('zoomend moveend', () => this.refreshMarkers());
        this.addHooks();
        this.refreshLabels();
    }

    onEachFeature(groupName, feature, layer) {
        if (groupName !== 'land_parcels') return;
        layer.on('click', () => {
            if (this.selectable(layer)) this.toggle(layer);
        });
    }

    addHooks() {
        listen(HajimariEvents.splitForm.success, ({ response }) => {
            const group = this.landParcelsFeatureGroup;
            const old = this.findLayer(response.oldLandParcelId, 'land_parcels');
            this.stopSplit();
            if (old) group.removeLayer(old);
            (response.newLandParcels || []).forEach((landParcel) => group.addData(landParcel));
            this.refreshLabels();
            this.refreshMarkers();
        });
    }

    // Land parcels shown (and selectable) once the activity form is filled
    showLandParcels(visible) {
        const group = this.landParcelsFeatureGroup;
        if (!group) return;
        if (visible) {
            group.addTo(this.map);
            this.parcelMarkers.addTo(this.map);
        } else {
            this.stopSplit();
            group.remove();
            this.parcelMarkers.remove();
        }
        this.refreshMarkers();
    }

    // Land parcels without activity can be selected
    selectable(layer) {
        const properties = (layer.feature && layer.feature.properties) || {};
        return properties.activityId == null && properties.activity_id == null;
    }

    select(id) {
        const layer = this.findLayer(id, 'land_parcels');
        if (layer && !layer.selected) this.toggle(layer);
        return layer;
    }

    unselect(id) {
        const layer = this.findLayer(id, 'land_parcels');
        if (layer && layer.selected) this.toggle(layer);
        return layer;
    }

    toggle(layer) {
        layer.selected = !layer.selected;
        if (layer.selected) {
            layer.setStyle(SELECTED_STYLE);
        } else {
            this.landParcelsFeatureGroup.resetStyle(layer);
        }
        this.refreshMarkers();
        emit(layer.selected ? MapEvents.select.select : MapEvents.select.unselect, { uuid: layer.feature.properties.uuid });
    }

    // Ghost markers of the selectable land parcels: "+" (select) and
    // "scissors" (cut) side by side, "-" (unselect) once selected
    refreshMarkers() {
        this.parcelMarkers.clearLayers();
        const group = this.landParcelsFeatureGroup;
        if (!group || !this.map.hasLayer(group) || this.splitting) return;
        const bounds = this.map.getBounds();
        group.getLayers().forEach((layer) => {
            if (!this.selectable(layer) || !layer.getCenter) return;
            const center = layer.getCenter();
            if (!bounds.contains(center)) return;
            const point = this.map.latLngToContainerPoint(center);
            const at = (offset) => this.map.containerPointToLatLng(L.point(point.x + offset, point.y));
            if (layer.selected) {
                this.marker(center, 'deletion-ghost-icon', () => this.toggle(layer));
            } else {
                this.marker(at(-MARKER_GUTTER), 'insertion-ghost-icon', () => this.toggle(layer));
                this.marker(at(MARKER_GUTTER), 'cut-ghost-icon', () => this.startSplit(layer.feature.properties.uuid));
            }
        });
    }

    marker(latLng, className, onClick) {
        const marker = L.marker(latLng, { icon: ghostIcon(className) });
        marker.on('click', onClick);
        marker.addTo(this.parcelMarkers);
        return marker;
    }

    // Cut of a land parcel by a drawn line (split:select when started,
    // split:change with the parts computed by the server)
    startSplit(id) {
        this.stopSplit();
        const layer = this.centerLayer(id, true, 'land_parcels');
        if (!layer || !L.Draw || !L.Draw.Polyline) return;
        if (layer.selected) this.toggle(layer);
        this.splitting = layer;
        this.refreshMarkers();
        layer.setStyle(CUT_STYLE);
        const { properties } = layer.feature;
        emit(MapEvents.split.select, { uuid: properties.uuid, type: this.mode });
        this.splitGroup = L.featureGroup().addTo(this.map);
        this.cutter = new L.Draw.Polyline(this.map, { shapeOptions: { color: '#f34d00', weight: 3 } });
        this.onCutCreated = (event) => {
            if (event.layerType !== 'polyline') return;
            const line = event.layer.toGeoJSON().geometry;
            http.get(splitPreviewUrl(properties.uuid), { params: { line: JSON.stringify(line) } }).then(({ data }) => {
                if (this.splitting !== layer) return;
                this.splitGroup.clearLayers();
                const parts = (data && data.features) || [];
                parts.forEach((part, index) => {
                    L.geoJSON(part, { style: () => ({ className: `leaflet-polygon-slice c-${index % 12}`, weight: 1, fillOpacity: 0.35 }) })
                        .bindTooltip(String(part.properties.num), { permanent: true, direction: 'center', className: 'leaflet-polygon-slice-icon' })
                        .addTo(this.splitGroup);
                });
                emit(MapEvents.split.change, {
                    old: { uuid: properties.uuid, name: properties.name },
                    new: parts.map((part, index) => ({
                        num: part.properties.num,
                        area: part.properties.area,
                        perimeter: part.properties.perimeter != null ? part.properties.perimeter : perimeterOf(part.geometry),
                        color: `c-${index % 12}`,
                        shape: { type: 'Feature', geometry: part.geometry, properties: {} },
                    })),
                });
            }).catch((error) => console.error('Hajimari split', error)).finally(() => {
                if (this.cutter) this.cutter.enable();
            });
        };
        this.map.on(L.Draw.Event.CREATED, this.onCutCreated);
        this.cutter.enable();
    }

    stopSplit() {
        if (this.cutter) this.cutter.disable();
        this.cutter = null;
        if (this.onCutCreated) this.map.off(L.Draw.Event.CREATED, this.onCutCreated);
        this.onCutCreated = null;
        if (this.splitGroup) this.map.removeLayer(this.splitGroup);
        this.splitGroup = null;
        if (this.splitting && this.landParcelsFeatureGroup.hasLayer(this.splitting)) this.landParcelsFeatureGroup.resetStyle(this.splitting);
        const wasSplitting = this.splitting;
        this.splitting = null;
        if (wasSplitting) this.refreshMarkers();
    }
}

registerMapType('VegetalActivities', VegetalActivitiesMap);
