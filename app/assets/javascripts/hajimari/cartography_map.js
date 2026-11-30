// Map of the wizard steps built with the Cartography library (former
// cartography/map.js of the core, removed with the cartography gem): the
// element rendered by the cartography helper (data-cartography) gets a
// Cartography.Map whose events are dispatched on document as MapEvents.
// The Cartography library itself (window.Cartography) is not shipped by
// the core anymore: without it the maps are not set up.
import { MapEvents, emit, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { dispatch } from 'lib/dom';

const FORWARDED = [
    ['new', 'start'], ['new', 'complete'], ['new', 'cancel'], ['new', 'change'],
    ['split', 'start'], ['split', 'complete'], ['split', 'cancel'], ['split', 'change'],
    ['split', 'select'], ['split', 'cutting'],
    ['shapeDraw', 'start'], ['shapeDraw', 'draw'], ['shapeDraw', 'edit'], ['shapeDraw', 'warn'],
    ['edit', 'change'],
    ['select', 'select'], ['select', 'unselect'], ['select', 'selected'],
];

export class Map {
    constructor(el, options = {}) {
        this.el = el;
        dispatch(this.el, MapEvents.initializing, this);
        this._cartography = new window.Cartography.Map(this.el, options);
        this.initHooks();
    }

    initHooks() {
        const events = window.Cartography.Events || {};
        FORWARDED.forEach(([group, name]) => {
            const cartographyEvent = events[group] && events[group][name];
            if (!cartographyEvent) return;
            this._cartography.map.on(cartographyEvent, (event) => emit(MapEvents[group][name], event.data));
        });
    }

    addControl(...args) {
        return this._cartography.addControl(...args);
    }

    getMap() {
        return this._cartography.getMap();
    }

    getZoom() {
        return this._cartography.map.getZoom();
    }

    getFeatureGroup(options = {}) {
        return this._cartography.getFeatureGroup(options);
    }

    boundingBox() {
        return this._cartography.map.getBounds().toBBoxString();
    }

    getBounds() {
        return this._cartography.map.getBounds();
    }

    fitBounds(bounds) {
        return this._cartography.map.fitBounds(bounds);
    }

    center(...args) {
        this._cartography.center(...args);
    }

    edit(...args) {
        return this._cartography.edit(...args);
    }

    destroy(...args) {
        this._cartography.destroy(...args);
    }

    select(...args) {
        return this._cartography.select(...args);
    }

    unselectMany(...args) {
        this._cartography.unselectMany(...args);
    }

    unselect(...args) {
        this._cartography.unselect(...args);
    }

    setView(...args) {
        return this._cartography.setView(...args);
    }

    getMode(...args) {
        return this._cartography.getMode(...args);
    }

    centerLayer(...args) {
        return this._cartography.centerLayer(...args);
    }

    removeControl(...args) {
        return this._cartography.removeControl(...args);
    }

    on(eventName, handler) {
        this._cartography.map.on(eventName, handler);
    }

    // GET of JSON data, onSuccess called with the map as this
    asyncLoading(url, onSuccess, layerName) {
        if (!url) return undefined;

        this[`_${layerName}Loading`] = true;
        return fetch(url, { headers: { Accept: 'application/json', 'X-Requested-With': 'XMLHttpRequest' }, credentials: 'same-origin' })
            .then((response) => (response.ok ? response.json() : Promise.reject(response)))
            .then((data) => onSuccess.call(this, data))
            .catch(() => {})
            .finally(() => {
                this[`_${layerName}Loading`] = false;
            });
    }
}

// Map classes by the type option of the cartography helper
// (SelectableRegisteredLayer, VegetalActivities)
export const mapTypes = {};

export function registerMapType(name, klass) {
    mapTypes[name] = klass;
}

onPage(() => {
    const element = document.querySelector('[data-cartography]');
    if (!element) return;
    if (!window.Cartography || !window.Cartography.Map) {
        console.warn('Hajimari: the Cartography library is not loaded, the map of this step is not available');
        return;
    }

    const options = JSON.parse(element.dataset.cartography);
    const klass = (options.type && mapTypes[options.type]) || Map;
    state.map = new klass(element, options);
});
