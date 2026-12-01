// Map of the wizard steps on Leaflet and Leaflet.draw (provided by the core
// lib/leaflet module), replacing the Cartography library removed from the
// core. The element rendered by the hajimari_map helper (data-hajimari-map:
// map_config options, layers and GeoJSON series) gets a WizardMap, or the
// class registered for its type option (SelectableRegisteredLayer,
// VegetalActivities). Its events are dispatched on document (MapEvents) with
// the data of the former Cartography events:
// - new:complete { uuid, type, shape (GeoJSON feature), area (m²), centroid }
//   when a shape is added to the edition layer (drawn or registered shape)
// - new:cancel { uuid, referenceId } when a registered shape is removed
// - edit:change { uuid, type, shape, area, centroid } while a shape is edited
// - shapeDraw:start/draw/edit { measure } for the measure cards
// Map backgrounds, labels and area computations are taken from the cvi-map
// controller of ekylibre-viti.
import L from 'leaflet';
import 'lib/leaflet';
import { MapEvents, emit, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';

const DEFAULT_CENTER = { lat: 46.74738913515841, lng: 2.493896484375 };
const LABEL_MIN_ZOOM = 16;
const EDIT_STYLE = { color: '#1195F5', fillColor: '#1195F5', opacity: 1, fillOpacity: 0.35, dashArray: null };

export function escapeHTML(value) {
    const element = document.createElement('div');
    element.textContent = value == null ? '' : String(value);
    return element.innerHTML;
}

export function uuid() {
    if (window.crypto && window.crypto.randomUUID) return window.crypto.randomUUID();
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
        const r = Math.floor(Math.random() * 16);
        return (c === 'x' ? r : ((r % 4) + 8)).toString(16);
    });
}

// Polygons (outer ring then holes) of a GeoJSON geometry
function polygonsOf(geometry) {
    if (!geometry) return [];
    if (geometry.type === 'MultiPolygon') return geometry.coordinates;
    if (geometry.type === 'Polygon') return [geometry.coordinates];
    return [];
}

function ringArea(ring) {
    if (!L.GeometryUtil || !L.GeometryUtil.geodesicArea || ring.length < 3) return 0;
    return L.GeometryUtil.geodesicArea(ring.map(([lng, lat]) => L.latLng(lat, lng)));
}

// Geodesic area (m²) of a GeoJSON geometry, holes excluded
export function areaOf(geometry) {
    return polygonsOf(geometry).reduce((total, rings) => rings.reduce((sum, ring, index) => (index === 0 ? sum + ringArea(ring) : sum - ringArea(ring)), total), 0);
}

// Length (m) of a list of lat/lngs, closed or not
export function lengthOf(latlngs, closed = true) {
    let length = 0;
    for (let index = 1; index < latlngs.length; index += 1) length += L.latLng(latlngs[index - 1]).distanceTo(latlngs[index]);
    if (closed && latlngs.length > 2) length += L.latLng(latlngs[latlngs.length - 1]).distanceTo(latlngs[0]);
    return length;
}

// Perimeter (m) of the outer rings of a GeoJSON geometry
export function perimeterOf(geometry) {
    return polygonsOf(geometry).reduce((total, rings) => total + lengthOf((rings[0] || []).map(([lng, lat]) => L.latLng(lat, lng))), 0);
}

export class WizardMap {
    constructor(element, options = {}) {
        this.element = element;
        this.options = options;
        this.groups = {};
        this.map = L.map(element, { maxZoom: 22, zoomControl: true, scrollWheelZoom: true, ...(options.map || {}) });
        if (L.control.fullscreen) this.map.addControl(L.control.fullscreen({ position: 'topleft' }));
        this.map.addControl(new L.Control.Scale({ imperial: false, maxWidth: 200 }));
        const backgrounds = this.backgroundLayers(options.backgrounds || []);
        this.layersControl = L.control.layers(backgrounds, {}, (options.controlLayers || { position: 'topright' })).addTo(this.map);

        (options.layers || []).forEach((layer) => this.addGroup(layer, (options.series || {})[layer.serie]));
        if (!this.groups.edition) this.addGroup({ name: 'edition', serie: 'edition' }, null);
        // The core patches Leaflet.draw with the reactive measures (lib/leaflet):
        // drawing a polygon or a line needs this control on the map
        if (L.ReactiveMeasureControl) {
            this.map.addControl(new L.ReactiveMeasureControl(this.groups.edition, { position: 'bottomleft', metric: true, feet: false, tooltip: true }));
        }
        this.mainGroup = Object.values(this.groups).find((group) => group.hajimariLayer.serie === 'main') || Object.values(this.groups)[0];
        this.groups.edition.on('layeradd', (event) => this.onEditionLayerAdd(event.layer));
        this.groups.edition.on('layerremove', (event) => this.onEditionLayerRemove(event.layer));

        this.map.on('zoomend', () => this.refreshLabels());
        this.setView();
        this.refreshLabels();
    }

    // Tile layers of the backgrounds of map_config (copied from the
    // cvi-map controller of ekylibre-viti)
    backgroundLayers(backgrounds) {
        const layers = {};
        let selected = null;
        backgrounds.forEach((background) => {
            if (!background.url) return;
            const options = Object.fromEntries(Object.entries({
                attribution: background.attribution,
                minZoom: background.minZoom,
                // Beyond its last level of tiles, the background is scaled
                // up instead of disappearing (grey map at the zoom of the map)
                maxNativeZoom: background.maxZoom,
                maxZoom: this.map.getMaxZoom(),
                subdomains: background.subdomains || undefined,
                tms: background.tms,
                opacity: background.opacity != null ? background.opacity / 100.0 : undefined,
            }).filter(([, value]) => value != null && value !== ''));
            const layer = L.tileLayer(background.url, options);
            layers[background.name || background.referenceName] = layer;
            if (selected == null || background.byDefault) selected = layer;
        });
        if (selected == null) {
            selected = L.tileLayer.provider('OpenStreetMap.HOT', { maxNativeZoom: 19, maxZoom: this.map.getMaxZoom() });
            layers.OpenStreetMap = selected;
        }
        selected.addTo(this.map);
        return layers;
    }

    // Style of a layer: its style option, else the properties of the
    // features (color…), else the style of the edition layer (properties.style)
    styleFor(layer) {
        if (layer.style && typeof layer.style === 'object') return () => ({ ...layer.style });
        if (layer.name === 'edition') {
            return (feature) => {
                const properties = (feature && feature.properties) || {};
                const style = properties.style || {};
                const color = style.color || properties.color || '#1195F5';
                return { color, fillColor: color, fillOpacity: style.opacity || 0.35, opacity: 1, fill: true, weight: 2 };
            };
        }
        return (feature) => ({ weight: 2, fillOpacity: 0.35, ...((feature && feature.properties) || {}) });
    }

    addGroup(layer, data) {
        const group = L.geoJSON(null, {
            style: this.styleFor(layer),
            onEachFeature: (feature, featureLayer) => {
                feature.properties = feature.properties || {};
                if (!feature.properties.uuid) feature.properties.uuid = uuid();
                this.onEachFeature(layer.name, feature, featureLayer);
            },
        });
        group.hajimariLayer = layer;
        if (data) group.addData(data);
        group.addTo(this.map);
        this.groups[layer.name] = group;
        this.layersControl.addOverlay(group, layer.label || layer.name);
        return group;
    }

    // Hook of the map types
    onEachFeature(_groupName, _feature, _layer) {}

    onEditionLayerAdd(_layer) {}

    onEditionLayerRemove(_layer) {}

    getMap() {
        return this.map;
    }

    getZoom() {
        return this.map.getZoom();
    }

    getBounds() {
        return this.map.getBounds();
    }

    boundingBox() {
        return this.map.getBounds().toBBoxString();
    }

    fitBounds(bounds) {
        return this.map.fitBounds(bounds, { maxZoom: 21 });
    }

    getFeatureGroup({ name } = {}) {
        return name ? this.groups[name] : this.mainGroup;
    }

    // Fits the map to the main layer or centers it on the default center
    setView() {
        const bounds = this.mainGroup && this.mainGroup.getBounds();
        if (bounds && bounds.isValid()) {
            this.fitBounds(bounds);
        } else {
            const zoom = (this.options.map && this.options.map.zoom) || 6;
            this.center(this.options.defaultCenter || DEFAULT_CENTER, zoom);
        }
    }

    center(latLng, zoom = 18) {
        if (!latLng || latLng.lat == null || latLng.lng == null) return;
        this.map.setView(L.latLng(latLng.lat, latLng.lng), zoom);
    }

    findLayer(id, groupName = undefined) {
        const group = this.getFeatureGroup({ name: groupName });
        if (!group) return undefined;
        return group.getLayers().find((layer) => layer.feature && layer.feature.properties && String(layer.feature.properties.uuid) === String(id));
    }

    centerLayer(id, center = true, groupName = undefined) {
        const layer = this.findLayer(id, groupName);
        if (center && layer && layer.getBounds) this.fitBounds(layer.getBounds());
        return layer;
    }

    // Removes a shape (a registered shape removed from the edition layer is
    // given back by new:cancel)
    destroy(id, groupName = undefined) {
        const group = this.getFeatureGroup({ name: groupName });
        const layer = this.findLayer(id, groupName);
        if (!group || !layer) return;
        if (this.edited === layer) this.stopEditing();
        group.removeLayer(layer);
        const { referenceId } = layer.feature.properties;
        if (group === this.groups.edition && referenceId != null) emit(MapEvents.new.cancel, { uuid: layer.feature.properties.uuid, referenceId });
    }

    // Data of the new/edit events of a shape of the edition layer
    shapeData(layer) {
        const feature = layer.toGeoJSON(17);
        feature.properties = { ...layer.feature.properties, type: this.mode };
        return {
            uuid: feature.properties.uuid,
            type: this.mode,
            shape: feature,
            area: areaOf(feature.geometry),
            centroid: layer.getCenter ? layer.getCenter() : null,
        };
    }

    // Adds a GeoJSON feature to the edition layer
    addShape(feature) {
        const clone = JSON.parse(JSON.stringify(feature));
        clone.properties = clone.properties || {};
        clone.properties.uuid = clone.properties.uuid || uuid();
        this.groups.edition.addData(clone);
        const layer = this.findLayer(clone.properties.uuid, 'edition');
        if (!layer) return undefined;
        emit(MapEvents.new.complete, this.shapeData(layer));
        return layer;
    }

    // Drawing of polygons added to the edition layer (shapeDraw:* events
    // for the measures, new:complete when a polygon is closed)
    startDrawing() {
        this.stopDrawing();
        this.drawer = new L.Draw.Polygon(this.map, {
            allowIntersection: false,
            showArea: false,
            shapeOptions: { ...EDIT_STYLE, weight: 2 },
        });
        this.drawStarted = false;
        this.onDrawVertex = () => {
            const latlngs = this.drawer && this.drawer._poly ? this.drawer._poly.getLatLngs() : [];
            if (!this.drawStarted && latlngs.length > 0) {
                this.drawStarted = true;
                emit(MapEvents.shapeDraw.start, {});
            }
            const ring = latlngs.map((latlng) => [latlng.lng, latlng.lat]);
            emit(MapEvents.shapeDraw.draw, { measure: { area: ringArea(ring), perimeter: lengthOf(latlngs) } });
        };
        this.onDrawCreated = (event) => {
            if (event.layerType !== 'polygon') return;
            this.addShape(event.layer.toGeoJSON(17));
        };
        this.map.on(L.Draw.Event.DRAWVERTEX, this.onDrawVertex);
        this.map.on(L.Draw.Event.CREATED, this.onDrawCreated);
        this.drawer.enable();
    }

    restartDrawing() {
        if (this.drawer || this.onDrawCreated) this.startDrawing();
    }

    stopDrawing() {
        if (this.drawer) this.drawer.disable();
        this.drawer = null;
        if (this.onDrawVertex) this.map.off(L.Draw.Event.DRAWVERTEX, this.onDrawVertex);
        if (this.onDrawCreated) this.map.off(L.Draw.Event.CREATED, this.onDrawCreated);
        this.onDrawVertex = null;
        this.onDrawCreated = null;
    }

    // Edition of the vertices of a shape (edit:change and shapeDraw:edit
    // events on each change)
    edit(id, groupName = 'edition') {
        this.stopEditing();
        const layer = this.findLayer(id, groupName);
        if (!layer || !layer.editing) return undefined;
        layer.setStyle(EDIT_STYLE);
        layer.editing.enable();
        this.edited = layer;
        this.onEdit = () => {
            const data = this.shapeData(layer);
            emit(MapEvents.edit.change, data);
            emit(MapEvents.shapeDraw.edit, { measure: { extrapolatedArea: data.area, perimeter: perimeterOf(data.shape.geometry) } });
        };
        layer.on('edit', this.onEdit);
        this.onEdit();
        return layer;
    }

    stopEditing() {
        if (!this.edited) return;
        const layer = this.edited;
        if (layer.editing) layer.editing.disable();
        if (this.onEdit) layer.off('edit', this.onEdit);
        const group = this.getFeatureGroup({ name: 'edition' });
        if (group && group.hasLayer(layer)) group.resetStyle(layer);
        this.edited = null;
        this.onEdit = null;
    }

    // Names of the shapes shown at high zoom (former labels of Cartography)
    refreshLabels() {
        const visible = this.map.getZoom() >= LABEL_MIN_ZOOM;
        Object.values(this.groups).forEach((group) => {
            if (group.hajimariLayer.labels === false) return;
            group.getLayers().forEach((layer) => {
                const name = layer.feature && layer.feature.properties && layer.feature.properties.name;
                if (visible && name && !layer.getTooltip()) {
                    layer.bindTooltip(escapeHTML(name), { permanent: true, direction: 'center', className: 'hajimari-map-label' });
                } else if ((!visible || !name) && layer.getTooltip()) {
                    layer.unbindTooltip();
                }
            });
        });
    }

    remove() {
        this.stopDrawing();
        this.stopEditing();
        this.map.remove();
    }
}

// Map classes by the type option of the hajimari_map helper
export const mapTypes = {};

export function registerMapType(name, klass) {
    mapTypes[name] = klass;
}

onPage(() => {
    const element = document.querySelector('[data-hajimari-map]');
    if (!element) return;
    const options = JSON.parse(element.dataset.hajimariMap);
    const klass = (options.type && mapTypes[options.type]) || WizardMap;
    state.map = new klass(element, options);
});
