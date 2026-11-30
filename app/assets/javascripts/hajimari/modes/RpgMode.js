// Setup mode selecting registered shapes (RPG parcels, cadastral buildings)
import { MapEvents, listen } from 'hajimari/events';
import { selectedIds, setSelectedIds } from 'hajimari/map/selectable_registered_layer_map';
import { state } from 'hajimari/state';

export class RpgMode {
    _onSelect(resource) {
        const ids = selectedIds();
        const referenceId = resource.referenceId || resource.shape.properties.referenceId;

        if (ids.indexOf(referenceId) === -1) setSelectedIds([...ids, referenceId]);
        state.map.displayRegisteredResources();
    }

    _onUnselect(resource) {
        const referenceId = resource.referenceId;
        setSelectedIds(selectedIds().filter((id) => id != referenceId));
        state.map.displayRegisteredResources();
    }

    enable() {
        const map = state.map.getMap();
        const zoomNotice = document.querySelector('.zoom-notice');

        map.on('zoomend', () => {
            if (!zoomNotice) return;
            zoomNotice.style.display = map.getZoom() >= state.map.registeredLayer.zoomLevel ? 'none' : 'block';
        });
        this.stopListening = [
            listen(MapEvents.new.complete, (resource) => this._onSelect(resource)),
            listen(MapEvents.new.cancel, (resource) => this._onUnselect(resource)),
        ];
        state.map.displayRegisteredResources();
        return this;
    }

    disable() {
        if (state.map._cropZonesLoading) {
            setTimeout(() => this.disable(), 100);
            return;
        }
        state.map.hideRegisteredResources();
        (this.stopListening || []).forEach((stop) => stop());
        this.stopListening = [];
    }
}
