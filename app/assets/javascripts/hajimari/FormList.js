(function (E, $) {
  E.hajimari.FormList = class FormList {
    constructor(
      element,
      formTemplate,
      formInputsTemplate,
      mode,
      resourceModel
    ) {
      this.element = element;
      this.headerElement = element.querySelector(".header");
      this.footerElement = element.querySelector(".footer");
      this.formTemplate = formTemplate;
      this.formInputsTemplate = formInputsTemplate;
      this.mode = mode;
      this.initialResourcesCount = parseInt(
        this.element.dataset.jsResourcesCount
      );
      this.resourceModel = resourceModel;
      this.referenceProp = this.element.dataset.jsReferenceProp;
      this.selected = [];
    }

    init() {
      $(document).on(E.Events.Map.new.complete, (_e, resource) => {
        const obj = this.resourceModel.fromCartographyObj(resource);
        this.addToForm(obj);
      });

      $(document).on(E.Events.Map.new.cancel, (_e, resource) => {
        this.removeFromForm(resource);
      });

      $(document).on(E.Events.Map.edit.change, (_e, resource) => {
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
        this.selected = [
          ...this.selected.filter(
            (selected) => selected[this.referenceProp] != resource[this.referenceProp]
          ),
        ];

        this.render();
        this.formElement
          .querySelector(
            `[data-${this.referenceProp}="${resource[this.referenceProp]}"]`
          )
          .remove();
      }
    }

    updateItem(resource) {
      const itemElement = this.formElement.querySelector(
        `li[data-${this.referenceProp}='${resource[this.referenceProp]}']`
      );
      itemElement.querySelector("input[name$='shape]]']").value =
        JSON.stringify(resource.shape);
    }

    bindEventOnForm() {
      $(this.formElement).on("ajax:success", (e, response) => {});

      $(this.formElement).on("ajax:error", (e, response) => {
        const errors = response.responseJSON.errors;
        this.removeErrors();
        this.displayErrors(errors);
      });
    }

    bindEventOnItem(resource) {
      let itemElement;
      itemElement = this.element.querySelector(
        `.inputs[data-${this.referenceProp}="${resource[this.referenceProp]}"]`
      );
      itemElement
        .querySelector(".target")
        .addEventListener("click", function () {
          E.map.centerLayer(resource.uuid, true, "edition");
        });

      itemElement.querySelector(".delete").addEventListener("click", () => {
        E.map.destroy(resource.uuid, "edition");
        this.removeFromForm(resource);
      });

      this.element
        .querySelector(".delete-all")
        .addEventListener("click", () => {
          itemElement.querySelector(".delete").click();
        });
    }

    removeErrors() {
      if (this.errorsElement.length == 0) {
        return;
      }
      this.errorsElement.remove();
    }

    displayErrors(errors) {
      const htmlErrorList = errors.map((error) => `<li>${error}</li>`);
      this.headerElement.insertAdjacentHTML(
        "afterend",
        `<ul class="errors">${htmlErrorList.join("")}</ul>`
      );
    }

    get formElement() {
      return this.element.querySelector("form");
    }

    get placeHolderElement() {
      return this.element.querySelector(".placeholder");
    }

    get errorsElement() {
      return this.element.querySelector(".errors");
    }

    listItemPresent(referenceId) {
      return this.selected.some((item) => {
        return item[this.referenceProp] == referenceId;
      });
    }

    renderItem(item) {
      this.formElement.insertAdjacentHTML(
        "beforeend",
        this.formInputsTemplate(
          item,
          this.initialResourcesCount + this.selected.length
        )
      );
    }

    renderForm() {
      if (this.formElement == null) {
        this.footerElement.insertAdjacentHTML(
          "beforebegin",
          this.formTemplate(this.mode)
        );
        this.bindEventOnForm();
      }
    }

    handleSubmitDisabling() {
      const submitButton = document.querySelector(`button[type='submit']`);

      if (this.selected.length >= 1) {
        this.placeHolderElement.style.display = "none";
        submitButton.disabled = false;
      } else {
        this.placeHolderElement.style.display = "block";
        submitButton.disabled = true;
      }
    }

    render() {
      this.renderForm();
      if (this.selected.length == 0) return false;
      this.handleSubmitDisabling();
    }
  };
})(ekylibre, jQuery);
