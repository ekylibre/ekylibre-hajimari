// Form of the new vegetal activity: production period and cycle from the
// chosen production (Lexicon)
import { onPage } from 'hajimari/events';
import { state } from 'hajimari/state';
import { error as errorTemplate } from 'hajimari/templates';
import { dispatch } from 'lib/dom';
import { selectorDetail, selectorFor } from 'lib/selector';
import { eventDetail } from 'lib/ujs';
import { MasterProductionService } from 'services/masterProductionService';

const DEFAULT_VITI_PRODUCTION = 'vine';

class VegetalActivityForm {
    constructor(formElement) {
        this.formElement = formElement;
        this.masterProductionService = new MasterProductionService();
        this.familyInput = formElement.querySelector('#hajimari_vegetal_activity_family');
        this.productionNatureInput = formElement.querySelector('#hajimari_vegetal_activity_production_reference_name');
        this.productionCycleInput = formElement.querySelector('#hajimari_vegetal_activity_production_cycle');
        this.startedOnInput = formElement.querySelector('input#hajimari_vegetal_activity_production_started_on');
        this.stoppedOnInput = formElement.querySelector('input#hajimari_vegetal_activity_production_stopped_on');
    }

    get stoppedOnYearSelect() {
        return document.querySelector('select#hajimari_vegetal_activity_production_stopped_on_year');
    }

    renderErrors(errors) {
        const errorContainerElement = document.querySelector('#errors');
        if (!errorContainerElement) return;
        errorContainerElement.replaceChildren();
        this.formElement.parentElement.parentElement.scrollIntoView();
        errorContainerElement.insertAdjacentHTML('afterbegin', errorTemplate(errors));
    }

    init() {
        if (this.familyInput) {
            this.familyInput.addEventListener('change', (event) => {
                const selector = this.productionNatureInput && selectorFor(this.productionNatureInput);
                if (event.target.value === 'vine_farming' && selector) selector.value(DEFAULT_VITI_PRODUCTION, true);
            });
        }

        if (this.productionCycleInput) {
            this.productionCycleInput.addEventListener('change', (event) => {
                if (event.target.value === 'annual') {
                    this.resetPerenialInputs();
                } else if (this.stoppedOnYearSelect) {
                    this.stoppedOnYearSelect.value = 0;
                    this.stoppedOnYearSelect.classList.add('disabled');
                }
            });
        }

        if (this.productionNatureInput) {
            const onChange = (event) => {
                if (!selectorDetail(event).wasInitializing) this.onProductionNatureChange();
            };
            this.productionNatureInput.addEventListener('selector:change', onChange);
            this.productionNatureInput.addEventListener('selector:cleared', onChange);
        }

        // Response of the remote form: errors (a success redirects)
        this.formElement.addEventListener('ajax:error', (event) => {
            const [xhr] = eventDetail(event);
            try {
                this.renderErrors(JSON.parse(xhr.responseText).errors || []);
            } catch (_error) {
                this.renderErrors([xhr.statusText || 'Error']);
            }
        });
    }

    onProductionNatureChange() {
        const valueField = this.productionNatureInput.parentElement.querySelector('.selector-value') || this.productionNatureInput.nextElementSibling;
        const productionNaturesId = valueField ? valueField.value : null;
        if (!productionNaturesId) return;

        this.reset();
        this.masterProductionService.get(productionNaturesId).then((productionNature) => {
            if (productionNature.started_on_year != null && productionNature.stopped_on_year != null
                && productionNature.started_on && productionNature.stopped_on) {
                this.setProductionPeriod(
                    productionNature.started_on,
                    productionNature.stopped_on,
                    productionNature.started_on_year,
                    productionNature.stopped_on_year,
                );
            }

            if (productionNature.cycle) this.setProductionCycle(productionNature.cycle);
        });
    }

    reset() {
        this.resetPerenialInputs();
        this.setProductionPeriod();
    }

    resetPerenialInputs() {
        if (this.stoppedOnYearSelect) this.stoppedOnYearSelect.classList.remove('disabled');
    }

    setDate(input, value) {
        if (!input) return;
        if (input._flatpickr) {
            input._flatpickr.setDate(value);
        } else {
            input.value = value || '';
        }
    }

    setProductionPeriod(startedOn, stoppedOn, startedOnYear, stoppedOnYear) {
        this.setDate(this.startedOnInput, startedOn);
        this.setDate(this.stoppedOnInput, stoppedOn);
        const startedOnYearSelect = document.querySelector('select#hajimari_vegetal_activity_production_started_on_year');
        if (startedOnYearSelect) startedOnYearSelect.value = startedOnYear ?? '';
        if (this.stoppedOnYearSelect) {
            this.stoppedOnYearSelect.value = stoppedOnYear ?? '';
            dispatch(this.stoppedOnYearSelect, 'change');
        }
    }

    setProductionCycle(type) {
        if (!this.productionCycleInput) return;
        this.productionCycleInput.value = type;
        dispatch(this.productionCycleInput, 'change');
    }
}

onPage(() => {
    const formElement = document.querySelector('form#new-vegetal-acitvity-form');
    if (!formElement) return;
    state.vegetalActivityForm = new VegetalActivityForm(formElement);
    state.vegetalActivityForm.init();
});
