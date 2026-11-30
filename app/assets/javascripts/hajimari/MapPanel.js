// Side panel of the map steps: setup modes (draw, RPG/RCB selection)
import { showModal } from 'lib/ekylibre_modal';

export class MapPanel {
    constructor(element, modes = undefined) {
        this.element = element;
        this.setupModeButtons = element.querySelectorAll('[data-js-setup-mode]');
        this.submitButton = element.querySelector('.panel-footer button');
        this.modes = modes;
    }

    init() {
        this.setupModeButtons.forEach((button) => button.addEventListener('click', () => {
            const previousMode = this.activeMode;
            const mode = button.dataset.jsSetupMode;
            if (previousMode == mode) return;

            if (previousMode == undefined) {
                document.querySelectorAll('.action.delete-all').forEach((element) => element.click());
            }

            if (previousMode !== undefined && document.querySelectorAll(`form[id$=${previousMode}] > li`).length > 0) {
                const modal = document.getElementById('change-mode-modal');
                modal.dataset.mode = mode;
                showModal(modal);
            } else {
                this.setMode(mode);
            }
        }));
    }

    get activeMode() {
        return this.element.dataset.activeMode;
    }

    updateCounter(count) {
        const counter = this.element.querySelector('.panel-header .sub-title');
        if (counter) counter.innerHTML = count;
    }

    setMode(mode) {
        this.element.dataset.activeMode = mode;
        if (this.currentMode) {
            this.currentMode.disable();
            this.currentMode = undefined;
        }
        this.currentMode = this.modes[mode].enable();
        this.showMode(mode);
        this.setSubmitButton(mode);
    }

    setSubmitButton(mode) {
        const submitButton = this.element.querySelector("button[type='submit']");
        const formId = submitButton.getAttribute('form');
        submitButton.setAttribute('form', formId.replace(/list-?(\w+)?$/, `list-${mode}`));
    }

    showMode(mode) {
        this.element.querySelectorAll('[data-mode]').forEach((element) => {
            element.style.display = 'none';
        });
        this.element.querySelector(`[data-mode="${mode}"]`).style.display = 'block';
    }
}
