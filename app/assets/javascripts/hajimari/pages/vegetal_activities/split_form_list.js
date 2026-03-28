(function(E, $) {
  E.Events.Hajimari = {};
  E.Events.Hajimari.splitForm = {};
  E.Events.Hajimari.splitForm.success = "ekylibre:hajimari:splitForm:success";
  E.Events.Hajimari.splitForm.error = "ekylibre:hajimari:splitForm:error";

  class SplitFormList {
    constructor(args) {
      this.element = args.element;
      this.headerElement = args.element.querySelector(".header");
      this.inputTemplate = args.inputTemplate;
      this.formTemplate = args.formTemplate;
      this.selected = [];
    }

    init() {
      $(document).on(E.Events.Map.split.change, (e, obj) => {
        this.oldObj = obj.old;
        this.render(obj);
      });
    }

    insertForm() {
      this.headerElement.insertAdjacentHTML(
        "afterend",
        this.formTemplate(this.oldObj)
      );
    }

    get formElement() {
      return this.element.querySelector("form");
    }

    bindEventOnForm() {
      $(this.formElement).on("ajax:success", (e, response) => {
        this.resetList();
        this.removeForm();
        $(document).trigger(E.Events.Hajimari.splitForm.success, {
          e,
          response,
        });
      });

      $(this.formElement).on("ajax:error", function(e, response) {
        $(document).trigger(E.Events.Hajimari.splitForm.error, { e, response });
      });
    }

    render(obj) {
      if (this.formElement == null && typeof this.formTemplate == "function") {
        this.insertForm();
        this.bindEventOnForm();
      }

      this.resetList();
      this.renderList(obj.old, obj.new);

      const submitButton = document.querySelector(
        `button[form=${this.formElement.id}]`
      );

      if (obj.new.length >= 2) {
        submitButton.disabled = false;
      } else {
        submitButton.disabled = true;
      }
    }

    renderList(old, items) {
      items
        .sort((a, b) => b.num - a.num)
        .forEach((item) => {
          this.formElement.insertAdjacentHTML(
            "afterbegin",
            this.inputTemplate(old, item)
          );
        });
    }

    resetList() {
      while (this.formElement.firstChild) {
        this.formElement.firstChild.remove();
      }
    }

    removeForm() {
      this.formElement.remove();
    }
  }

  E.onDomReady(function() {
    document
      .querySelectorAll("[data-js-init-split-form-list]")
      .forEach(function(element) {
        new SplitFormList({
          element: element,
          formTemplate: E.hajimari.templates.plotsSplitForm,
          inputTemplate: E.hajimari.templates.plotsSplitItem,
        }).init();
      });
  });
})(ekylibre, jQuery);
