// Panel of the vegetal activities step: the land parcels can be selected
// once the activity form is filled
import { onPage } from 'hajimari/events';
import { state } from 'hajimari/state';

class VegetalActivitiesMapPanel {
    constructor(element) {
        this.element = element;
        this.wasFormFilled = false;
        this.wizardElement = this.element.querySelector('.wizard');
    }

    init() {
        const update = () => {
            if (this.wasFormFilled === this.isFormFilled) return;

            if (this.isFormFilled) {
                this.enableLayerSelection();
                if (this.wizard) this.wizard.activeStep(1);
            } else {
                this.disableLayerSelection();
                if (this.wizard) this.wizard.disableStep(1);
            }
            this.wasFormFilled = this.isFormFilled;
        };
        this.element.querySelectorAll("[data-display='onInput']").forEach((element) => {
            element.addEventListener('change', update);
            // Selectors (production) set their value without change event
            element.addEventListener('selector:change', update);
            element.addEventListener('selector:cleared', update);
        });
    }

    get wizard() {
        return this.wizardElement && this.wizardElement.wizard;
    }

    enableLayerSelection() {
        if (state.map) state.map.landParcelsFeatureGroup.addTo(state.map.getMap());
    }

    disableLayerSelection() {
        if (state.map) state.map.landParcelsFeatureGroup.remove();
    }

    get isFormFilled() {
        return [...this.element.querySelectorAll("[data-display='onInput']")].every((element) => element.value.length > 0);
    }

    updateCounters(response) {
        this.element.querySelector('.panel-header .sub-title').innerHTML = response.counter;
        this.element.querySelector('li#planned-surface-area div.surface').innerHTML = response.planned_surface_area;
    }
}

onPage(() => {
    document.querySelectorAll("[data-js-init-map-panel='vegetal-activities']").forEach((element) => {
        state.mapPanel = new VegetalActivitiesMapPanel(element);
        state.mapPanel.init();
    });
});
