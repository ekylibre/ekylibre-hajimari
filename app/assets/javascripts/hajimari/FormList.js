// List of the shapes added on the map, with the hidden form sending them
// (create_many actions)
import { MapEvents, listen } from 'hajimari/events';
import { state } from 'hajimari/state';
import { eventDetail } from 'lib/ujs';

export class FormList {
    constructor(element, formTemplate, formInputsTemplate, mode, resourceModel) {
        this.element = element;
        this.headerElement = element.querySelector('.header');
        this.footerElement = element.querySelector('.footer');
        this.formTemplate = formTemplate;
        this.formInputsTemplate = formInputsTemplate;
        this.mode = mode;
        this.initialResourcesCount = parseInt(this.element.dataset.jsResourcesCount, 10) || 0;
        this.resourceModel = resourceModel;
        this.referenceProp = this.element.dataset.jsReferenceProp;
        this.selected = [];
        this.bindDeleteAll();
    }

    bindDeleteAll() {
        const deleteAll = this.element.querySelector('.delete-all');
        if (!deleteAll) return;
        deleteAll.addEventListener('click', () => {
            if (this.formElement) this.formElement.querySelectorAll('.inputs .delete').forEach((button) => button.click());
        });
    }

    init() {
        listen(MapEvents.new.complete, (resource) => {
            const obj = this.resourceModel.fromCartographyObj(resource);
            // The list of the other mode (drawn shapes without referenceId
            // for the RPG list) does not take the shape
            if (obj[this.referenceProp] == null) return;
            this.addToForm(obj);
        });

        listen(MapEvents.new.cancel, (resource) => {
            this.removeFromForm(resource);
        });

        listen(MapEvents.edit.change, (resource) => {
            const obj = this.resourceModel.fromCartographyObj(resource);
            this.updateItem(obj);
        });
    }

    addToForm(resource) {
        if (!this.listItemPresent(resource[this.referenceProp])) {
            this.selected.push(resource);
            this.render();
            this.renderItem(resource);
            this.bindEventOnItem(resource);
        }
    }

    removeFromForm(resource) {
        if (this.listItemPresent(resource[this.referenceProp])) {
            this.selected = this.selected.filter((selected) => selected[this.referenceProp] != resource[this.referenceProp]);

            this.render();
            const item = this.formElement.querySelector(`[data-${this.referenceProp.toLowerCase()}="${resource[this.referenceProp]}"]`);
            if (item) item.remove();
        }
    }

    updateItem(resource) {
        if (!this.formElement || resource[this.referenceProp] == null) return;
        const itemElement = this.formElement.querySelector(`li[data-${this.referenceProp.toLowerCase()}='${resource[this.referenceProp]}']`);
        if (!itemElement) return;
        itemElement.querySelector("input[name$='shape]]']").value = JSON.stringify(resource.geojsonShape || resource.shape);
    }

    bindEventOnForm() {
        this.formElement.addEventListener('ajax:error', (event) => {
            const [xhr] = eventDetail(event);
            let errors = [];
            try {
                errors = JSON.parse(xhr.responseText).errors || [];
            } catch (_error) {
                errors = [xhr.statusText || 'Error'];
            }
            this.removeErrors();
            this.displayErrors(errors);
        });
    }

    bindEventOnItem(resource) {
        const itemElement = this.element.querySelector(`.inputs[data-${this.referenceProp.toLowerCase()}="${resource[this.referenceProp]}"]`);
        itemElement.querySelector('.target').addEventListener('click', () => {
            state.map.centerLayer(resource.uuid, true, 'edition');
        });

        itemElement.querySelector('.delete').addEventListener('click', () => {
            state.map.destroy(resource.uuid, 'edition');
            this.removeFromForm(resource);
        });
    }

    removeErrors() {
        this.element.querySelectorAll('.errors').forEach((element) => element.replaceChildren());
    }

    displayErrors(errors) {
        const htmlErrorList = errors.map((error) => `<li>${error}</li>`);
        this.headerElement.insertAdjacentHTML('afterend', `<ul class="errors">${htmlErrorList.join('')}</ul>`);
    }

    get formElement() {
        return this.element.querySelector('form');
    }

    get placeHolderElement() {
        return this.element.querySelector('.placeholder');
    }

    get errorsElement() {
        return this.element.querySelector('.errors');
    }

    listItemPresent(referenceId) {
        return this.selected.some((item) => item[this.referenceProp] == referenceId);
    }

    renderItem(item) {
        this.formElement.insertAdjacentHTML('beforeend', this.formInputsTemplate(item, this.initialResourcesCount + this.selected.length));
    }

    renderForm() {
        if (this.formElement == null) {
            this.footerElement.insertAdjacentHTML('beforebegin', this.formTemplate(this.mode));
            this.bindEventOnForm();
        }
    }

    handleSubmitDisabling() {
        const submitButton = document.querySelector("button[type='submit']");

        if (this.selected.length >= 1) {
            this.placeHolderElement.style.display = 'none';
            if (submitButton) submitButton.disabled = false;
        } else {
            this.placeHolderElement.style.display = 'block';
            if (submitButton) submitButton.disabled = true;
        }
    }

    render() {
        this.renderForm();
        this.handleSubmitDisabling();
    }
}
