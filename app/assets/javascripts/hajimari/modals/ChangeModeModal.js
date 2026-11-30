// Confirmation of a setup mode change losing the shapes not saved yet
import { onPage } from 'hajimari/events';
import { setSelectedIds } from 'hajimari/map/selectable_registered_layer_map';
import { hideModal } from 'lib/ekylibre_modal';

onPage(() => {
    const element = document.getElementById('change-mode-modal');
    if (!element) return;

    element.querySelectorAll('[data-validate]').forEach((button) => button.addEventListener('click', (event) => {
        event.preventDefault();
        setSelectedIds([]);
        document.querySelectorAll('.action.delete-all').forEach((deleteAll) => deleteAll.click());
        const mode = element.dataset.mode;
        document.querySelectorAll('[data-js-init-map-panel]').forEach((panel) => delete panel.dataset.activeMode);
        const modeButton = document.querySelector(`[data-js-setup-mode='${mode}']`);
        if (modeButton) modeButton.click();
        hideModal(element);
    }));
});
