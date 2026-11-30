// Guide shown while a shape is drawn
import { MapEvents, listen, onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { hideModal, showModal } from 'lib/ekylibre_modal';

onPage(() => {
    const element = document.getElementById('drawing-modal');
    if (!element) return;

    element.querySelectorAll("[data-bs-dismiss='modal']").forEach((button) => button.addEventListener('click', () => {
        hideModal(element);
        state.map.restartDrawing();
    }));

    listen(MapEvents.shapeDraw.start, () => showModal(element));
    listen(MapEvents.new.complete, () => hideModal(element));
});
