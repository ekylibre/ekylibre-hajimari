(function (E, $) {
  class DrawingModal {
    constructor($element, options) {
      this.$element = $element;
      this.modalOptions = options;
      this.$dismissButton = $element.find("[data-dismiss='modal']");
    }

    init() {
      this.modal = this.$element.modal(this.modalOptions);
      this.$element.modal("hide");
      this.bindEvents();
    }

    bindEvents() {
      this.$dismissButton.on("click", () => {
        this.$element.modal("hide");

        E.map._cartography.controls.get("shape_draw").getControl().disable();

        E.map._cartography.controls.get("shape_draw").getControl().enable();
      });

      $(document).on(E.Events.Map.shapeDraw.start, () => {
        this.$element.modal("show");
      });

      $(document).on(E.Events.Map.new.complete, () => {
        this.$element.modal("hide");
      });
    }
  }

  E.onDomReady(function () {
    const options = { backdrop: "static", keyboard: false };
    const $element = $("#drawing-modal");

    if ($element.length == 0) {
      return;
    }

    new DrawingModal($element, options).init();
  });
})(ekylibre, jQuery);
