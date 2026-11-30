// Map showing the registered shapes (RPG parcels, cadastral buildings) of
// the bounding box above a zoom level, selectable to add them to the wizard
import { Map, registerMapType } from 'hajimari/cartography_map';
import { selectableRegisteredFeature } from 'hajimari/map/on_each_features/selectable_registered_feature';

// Ids of the registered shapes added by the user (former $('.map').data('selected-ids'))
export function selectedIds() {
    const element = document.querySelector('.map');
    return (element && element.hajimariSelectedIds) || [];
}

export function setSelectedIds(ids) {
    const element = document.querySelector('.map');
    if (element) element.hajimariSelectedIds = ids;
}

export class SelectableRegisteredLayerMap extends Map {
    constructor(el, options) {
        super(el, options);
        this.registeredLayer = { ...options.registeredLayer };
        this.backupSelectedIds = [];
    }

    displayRegisteredResources() {
        let url;
        this.backupSelectedIds = selectedIds();
        if (this._cropZonesLoading) return false;

        this._cartography.map.on('moveend', this.displayRegisteredResources, this);

        if (this.getZoom() < this.registeredLayer.zoomLevel && this._cartography.getOverlay(this.registeredLayer.name)) {
            const cropZonesLayer = this._cartography.getFeatureGroup({ name: this.registeredLayer.name });
            cropZonesLayer.getLayers().forEach((layer) => {
                layer.selected = false;
            });
            this._cartography.removeOverlay(this.registeredLayer.name);
        }

        if (this.getZoom() >= this.registeredLayer.zoomLevel) {
            const ids = selectedIds();
            const selectedIdsParams = ids.length > 0 ? `&selected_ids=${encodeURIComponent(ids.join(','))}` : '';
            url = `${this.registeredLayer.url}?bounding_box=${encodeURIComponent(this.boundingBox())}${selectedIdsParams}`;
        }

        return this.asyncLoading(url, this._onAsyncLoadingSuccess, 'cropZones');
    }

    hideRegisteredResources() {
        this._cartography.map.off('moveend', this.displayRegisteredResources, this);

        if (this._cartography.getOverlay(this.registeredLayer.name)) {
            const cropZonesLayer = this._cartography.getFeatureGroup({ name: this.registeredLayer.name });
            cropZonesLayer.getLayers().forEach((layer) => {
                layer.selected = false;
            });
            this._cartography.removeOverlay(this.registeredLayer.name);
        }
    }

    _registeredSerie(data) {
        const serie = { [this.registeredLayer.name]: data };
        return [
            serie,
            [
                {
                    name: this.registeredLayer.name,
                    label: this.registeredLayer.label,
                    type: 'simple',
                    index: true,
                    serie: this.registeredLayer.name,
                    onEachFeature: selectableRegisteredFeature,
                    style: this._registeredStyle,
                },
            ],
        ];
    }

    _onAsyncLoadingSuccess(data) {
        this._cartography.addOverlay(this._registeredSerie(data));
    }

    _registeredStyle(feature) {
        const color = feature.properties.intersected ? '#FF9D00' : '#1195F5';
        return {
            color,
            fillOpacity: 0,
            opacity: 1,
            dashArray: '6, 6',
            fill: false,
        };
    }
}

registerMapType('SelectableRegisteredLayer', SelectableRegisteredLayerMap);
