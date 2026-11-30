// Map showing the registered shapes (RPG parcels, cadastral buildings) of
// the bounding box above a zoom level (like the cadastral overlay of the
// cvi-map controller of ekylibre-viti), selectable to add them to the
// edition layer of the wizard: a "+" ghost marker adds a registered shape
// (new:complete), the "-" ghost marker of an added shape removes it
// (new:cancel). The shapes already added are not sent back by the server
// (selected_ids parameter).
import L from 'leaflet';
import http from 'lib/http';
import { WizardMap, registerMapType } from 'hajimari/map';

// Ids of the registered shapes added by the user (former $('.map').data('selected-ids'))
export function selectedIds() {
    const element = document.querySelector('.map');
    return (element && element.hajimariSelectedIds) || [];
}

export function setSelectedIds(ids) {
    const element = document.querySelector('.map');
    if (element) element.hajimariSelectedIds = ids;
}

export function ghostIcon(className) {
    return L.divIcon({ className: `ghost-icon ${className}`, iconSize: [40, 40] });
}

export class SelectableRegisteredLayerMap extends WizardMap {
    constructor(element, options) {
        super(element, options);
        this.registeredLayer = { ...options.registeredLayer };
        this.registeredGroup = L.geoJSON(null, {
            style: (feature) => this.registeredStyle(feature),
            onEachFeature: (feature, layer) => this.addInsertionMarker(feature, layer),
        });
        this.registeredMarkers = L.layerGroup();
        this.onMoveEnd = () => this.displayRegisteredResources();
    }

    registeredStyle(feature) {
        const color = feature.properties && feature.properties.intersected ? '#FF9D00' : '#1195F5';
        return { color, fillOpacity: 0, opacity: 1, dashArray: '6, 6', fill: true, weight: 2 };
    }

    // Loads the registered shapes of the bounding box (zoom level reached)
    displayRegisteredResources() {
        if (!this.registeredVisible) {
            this.registeredVisible = true;
            this.map.on('moveend', this.onMoveEnd);
        }
        if (this.getZoom() < this.registeredLayer.zoomLevel) {
            this.clearRegistered();
            return;
        }
        const request = (this.registeredRequest || 0) + 1;
        this.registeredRequest = request;
        const params = { bounding_box: this.boundingBox() };
        const ids = selectedIds();
        if (ids.length > 0) params.selected_ids = ids.join(',');
        http.get(this.registeredLayer.url, { params }).then(({ data }) => {
            if (request !== this.registeredRequest || !this.registeredVisible || this.getZoom() < this.registeredLayer.zoomLevel) return;
            this.clearRegistered();
            this.registeredGroup.addData(data || { type: 'FeatureCollection', features: [] });
            if (!this.map.hasLayer(this.registeredGroup)) {
                this.registeredGroup.addTo(this.map);
                this.registeredGroup.bringToBack();
                this.registeredMarkers.addTo(this.map);
                this.layersControl.addOverlay(this.registeredGroup, this.registeredLayer.label || this.registeredLayer.name);
            }
        }).catch((error) => console.error('Hajimari registered shapes', error));
    }

    hideRegisteredResources() {
        this.registeredVisible = false;
        this.registeredRequest = (this.registeredRequest || 0) + 1;
        this.map.off('moveend', this.onMoveEnd);
        this.clearRegistered();
        if (this.map.hasLayer(this.registeredGroup)) {
            this.map.removeLayer(this.registeredGroup);
            this.map.removeLayer(this.registeredMarkers);
            this.layersControl.removeLayer(this.registeredGroup);
        }
    }

    clearRegistered() {
        this.registeredGroup.clearLayers();
        this.registeredMarkers.clearLayers();
    }

    // "+" marker adding the registered shape to the edition layer, put once
    // the shape is on the map (onEachFeature is called before: the center
    // of a polygon is computed by Leaflet with the map)
    addInsertionMarker(feature, layer) {
        layer.once('add', () => this.putInsertionMarker(feature, layer));
    }

    putInsertionMarker(feature, layer) {
        if (!this.registeredGroup.hasLayer(layer)) return;
        const warning = feature.properties && feature.properties.intersected ? ' warning' : '';
        const marker = L.marker(layer.getCenter(), { icon: ghostIcon(`insertion-ghost-icon${warning}`) });
        marker.on('click', () => {
            const properties = { ...feature.properties, referenceId: feature.properties.id, style: { color: '#44B51B', opacity: 0.35 } };
            delete properties.id;
            delete properties.uuid;
            delete properties.intersected;
            this.registeredMarkers.removeLayer(marker);
            this.registeredGroup.removeLayer(layer);
            this.addShape({ type: 'Feature', geometry: feature.geometry, properties });
        });
        marker.addTo(this.registeredMarkers);
    }

    // "-" marker removing a registered shape from the edition layer
    onEditionLayerAdd(layer) {
        const properties = (layer.feature && layer.feature.properties) || {};
        if (properties.referenceId == null || !layer.getCenter) return;
        if (!this.editionMarkers) this.editionMarkers = L.layerGroup().addTo(this.map);
        const marker = L.marker(layer.getCenter(), { icon: ghostIcon('deletion-ghost-icon') });
        marker.on('click', () => this.destroy(properties.uuid, 'edition'));
        layer.hajimariMarker = marker;
        marker.addTo(this.editionMarkers);
    }

    onEditionLayerRemove(layer) {
        if (!layer.hajimariMarker) return;
        if (this.editionMarkers) this.editionMarkers.removeLayer(layer.hajimariMarker);
        delete layer.hajimariMarker;
    }
}

registerMapType('SelectableRegisteredLayer', SelectableRegisteredLayerMap);
