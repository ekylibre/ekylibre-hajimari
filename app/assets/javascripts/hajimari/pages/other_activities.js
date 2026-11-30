// Activities step: choice of the activity family then of the production,
// filling the activity form
import { onPage } from 'hajimari/events';
import { selectorDetail, selectorFor } from 'lib/selector';

const activityFamilyToVariety = {
    animal_farming: 'bos_taurus',
    tool_maintaining: 'equipment',
    administering: 'service',
};

function setValue(selector, value) {
    document.querySelectorAll(selector).forEach((input) => {
        input.value = value;
    });
}

const activityForm = {
    displayInputs() {
        const varietyLabel = document.querySelector('[for=activity_variety]');
        if (varietyLabel) varietyLabel.closest('.control-group, .field-group')?.classList.remove('hide');
        document.querySelector('#activity_name')?.closest('.display-input')?.classList.remove('hide');
        document.querySelector('#submit-other-activities')?.closest('.form-actions')?.classList.remove('hide');
    },

    handleVarietyInputVisibility(activityFamily) {
        const varietyLabel = document.querySelector('[for="activity_variety"]');
        if (!varietyLabel) return;
        varietyLabel.parentNode.classList.toggle('hide', activityFamily !== 'animal_farming');
    },

    resetInputsValues() {
        setValue('#activity_variety', '');
        setValue('[name="activity[variety]"]', '');
        setValue('#activity_name', '');
    },

    autoAffectValueToInputs(activity) {
        setValue('#activity_name', activity.dataset.translationName);
        setValue('#production_reference_name', activity.id);
        activity.classList.add('activity-selected');
        const variety = activityFamilyToVariety[activity.classList[0]];
        const varietyInput = document.getElementById('activity_variety');
        const selector = varietyInput && selectorFor(varietyInput);
        if (selector && variety) selector.value(variety);
    },
};

const activitySubFamilySelector = {
    hideList() {
        [...document.getElementsByClassName('show')].forEach((item) => {
            item.classList.remove('show');
            item.classList.add('hide');
        });
    },

    unselectPreviousElement(activity) {
        document.querySelectorAll(`.${activity.classList[0]}`).forEach((item) => item.classList.remove('activity-selected'));
        activityForm.autoAffectValueToInputs(activity);
    },

    resetAndSelectActivityList(activitySubFamily, activityFamily) {
        activitySubFamily.classList.remove('hide');
        activitySubFamily.classList.add('show');
        document.querySelector(`[data-toggle=${activityFamily}]`).classList.add('activity-selected');
        setValue('#activity_family', activityFamily);
    },
};

const activityFamilySelector = {
    unselectActivities(activitySubFamily) {
        [...document.getElementsByClassName('activity-selected')].forEach((item) => {
            item.classList.remove('activity-selected');
            if (activitySubFamily) activitySubFamily.classList.add('hide');
        });
        activitySubFamilySelector.hideList();
    },

    select(activitySubFamily, activityFamily) {
        activityForm.resetInputsValues();
        if (activitySubFamily && activitySubFamily.classList.contains('hide')) {
            activitySubFamilySelector.resetAndSelectActivityList(activitySubFamily, activityFamily);
        }
    },
};

onPage((signal) => {
    document.querySelectorAll('.hajimari .activity-collapse').forEach((element) => {
        element.addEventListener('click', (event) => {
            event.preventDefault();
            const activityFamily = element.dataset.toggle.toString();
            const activitySubFamily = document.getElementById(activityFamily);

            activityForm.displayInputs();
            activityForm.handleVarietyInputVisibility(activityFamily);
            activityFamilySelector.unselectActivities(activitySubFamily);
            activityFamilySelector.select(activitySubFamily, activityFamily);
        });
    });

    const productions = ['animal_farming', 'processing', 'wine_making', 'tool_maintaining', 'service_delivering', 'administering']
        .map((className) => `.hajimari .${className}`);
    document.querySelectorAll(productions.join(',')).forEach((element) => {
        element.addEventListener('click', () => activitySubFamilySelector.unselectPreviousElement(element));
    });

    // The variety chosen names the activity
    document.addEventListener('selector:change', (event) => {
        const input = event.target;
        if (!(input instanceof Element) || !input.matches("input[name='activity[variety]']")) return;
        const { selected } = selectorDetail(event);
        const label = selected && selected.dataset ? selected.dataset.itemLabel : undefined;
        if (label) setValue("[name='activity[name]']", label);
    }, { signal });
});
