(function (E, $) {
  class SplitModal {
    constructor($element, options) {
      this.$element = $element;
      this.modalOptions = options;
      this.$dismissButton = $element.find("[data-dismiss='modal']");
    }

    init() {
      this.modal = this.$element.modal(this.modalOptions);
      this.bindEvents();
    }

    bindEvents() {
      this.$dismissButton.on("click", () => {
        E.map.removeControl("shape_cut");
        this.$element.modal("hide");
        $("#split-modal form").remove();
      });

      $(document).on(E.Events.Hajimari.splitForm.success, () => {
        this.$element.modal("hide");
      });
    }
  }

  E.onDomReady(function () {
    $(document).on(E.Events.Map.split.select, function (_e) {
      const options = { backdrop: "static", keyboard: false };
      const $element = $("#split-modal");
      if ($element.length == 0) {
        return;
      }

      new SplitModal($element, options).init();
    });
  });
})(ekylibre, jQuery);
