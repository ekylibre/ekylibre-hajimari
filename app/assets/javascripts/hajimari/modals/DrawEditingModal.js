// Validation of a shape drawn by hand
import { MapEvents, listen, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { hideModal, showModal } from 'lib/ekylibre_modal';

function restartDrawing() {
    const control = state.map._cartography.controls.get('shape_draw').getControl();
    control.disable();
    control.enable();
}

onPage(() => {
    const element = document.getElementById('draw-editing-modal');
    if (!element) return;

    listen(MapEvents.new.complete, (resource) => {
        if (resource.shape && resource.shape.properties && resource.shape.properties.referenceId !== undefined) return;
        element.dataset.uuid = resource.uuid;
        showModal(element);
    });

    element.querySelectorAll("[data-bs-dismiss='modal']").forEach((button) => button.addEventListener('click', () => {
        const uuid = element.dataset.uuid;
        if (uuid) {
            state.map.destroy(uuid, 'edition');
            const deleteButton = document.querySelector(`li[data-uuid='${uuid}'] > .delete`);
            if (deleteButton) deleteButton.click();
        }
        hideModal(element);
        restartDrawing();
    }));

    const validateButton = element.querySelector('#validate');
    if (validateButton) {
        validateButton.addEventListener('click', () => {
            const uuid = element.dataset.uuid;
            if (!uuid) return;
            const geojson = state.map.select(uuid, false, 'edition', false).toGeoJSON();
            if (geojson) {
                state.map.destroy(uuid, 'edition');
                state.map._cartography.getFeatureGroup({ name: 'edition' }).addData(geojson);
            } else {
                state.map.edit(uuid, 'edition', { cancel: true });
            }
            hideModal(element);
            restartDrawing();
        });
    }
});
