// Parts of a land parcel cut on the map, sent by the split form
import { HajimariEvents, MapEvents, emit, listen, onPage } from 'hajimari/events';
import { plotsSplitForm, plotsSplitItem } from 'hajimari/templates';
import { eventDetail } from 'lib/ujs';

class SplitFormList {
    constructor({ element, inputTemplate, formTemplate }) {
        this.element = element;
        this.headerElement = element.querySelector('.header');
        this.inputTemplate = inputTemplate;
        this.formTemplate = formTemplate;
        this.selected = [];
    }

    init() {
        listen(MapEvents.split.change, (obj) => {
            this.oldObj = obj.old;
            this.render(obj);
        });
    }

    insertForm() {
        this.headerElement.insertAdjacentHTML('afterend', this.formTemplate(this.oldObj));
    }

    get formElement() {
        return this.element.querySelector('form');
    }

    bindEventOnForm() {
        const form = this.formElement;
        form.addEventListener('ajax:success', (event) => {
            const [response] = eventDetail(event);
            this.resetList();
            this.removeForm();
            emit(HajimariEvents.splitForm.success, { event, response });
        });

        form.addEventListener('ajax:error', (event) => {
            const [response] = eventDetail(event);
            emit(HajimariEvents.splitForm.error, { event, response });
        });
    }

    render(obj) {
        if (this.formElement == null && typeof this.formTemplate === 'function') {
            this.insertForm();
            this.bindEventOnForm();
        }

        this.resetList();
        this.renderList(obj.old, obj.new);

        const submitButton = document.querySelector(`button[form=${this.formElement.id}]`);
        if (submitButton) submitButton.disabled = obj.new.length < 2;
    }

    renderList(old, items) {
        items
            .sort((a, b) => b.num - a.num)
            .forEach((item) => this.formElement.insertAdjacentHTML('afterbegin', this.inputTemplate(old, item)));
    }

    resetList() {
        this.formElement.replaceChildren();
    }

    removeForm() {
        this.formElement.remove();
    }
}

onPage(() => {
    document.querySelectorAll('[data-js-init-split-form-list]').forEach((element) => {
        new SplitFormList({ element, formTemplate: plotsSplitForm, inputTemplate: plotsSplitItem }).init();
    });
});
