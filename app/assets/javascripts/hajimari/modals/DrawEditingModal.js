// Validation of a shape drawn by hand
import { MapEvents, listen, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { hideModal, showModal } from 'lib/ekylibre_modal';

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
        state.map.restartDrawing();
    }));

    const validateButton = element.querySelector('#validate');
    if (validateButton) {
        validateButton.addEventListener('click', () => {
            if (!element.dataset.uuid) return;
            // The shape is kept as drawn or edited: its vertices are frozen
            state.map.stopEditing();
            hideModal(element);
            state.map.restartDrawing();
        });
    }
});
