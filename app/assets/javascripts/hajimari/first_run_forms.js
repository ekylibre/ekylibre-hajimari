// Forms of the workers and equipments steps: the name fields are emptied
// once the record is added (the Turbo Stream response replaces the list)
import { onPage } from 'hajimari/events';

onPage((signal) => {
    document.addEventListener('ajax:success', (event) => {
        const form = event.target;
        if (!(form instanceof Element) || !form.matches('form.form--first-run')) return;
        ['#worker_first_name', '#worker_last_name', '#equipment_name'].forEach((selector) => {
            const input = form.querySelector(selector);
            if (input) input.value = '';
        });
    }, { signal });
});
