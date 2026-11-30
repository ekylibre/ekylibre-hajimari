// Cutting of a land parcel (vegetal activities step)
import { HajimariEvents, MapEvents, listen, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { hideModal, showModal } from 'lib/ekylibre_modal';

onPage(() => {
    const element = document.getElementById('split-modal');
    if (!element) return;

    element.querySelectorAll("[data-bs-dismiss='modal']").forEach((button) => button.addEventListener('click', () => {
        state.map.removeControl('shape_cut');
        hideModal(element);
        element.querySelectorAll('form').forEach((form) => form.remove());
    }));

    listen(HajimariEvents.splitForm.success, () => hideModal(element));
    listen(MapEvents.split.select, () => showModal(element));
});
