(function (E, $) {
  class DrawEditingModal {
    constructor($element, options) {
      this.$element = $element;
      this.modalOptions = options;
      this.$dismissButton = $element.find("[data-dismiss='modal']");
      this.$validateButton = $element.find("#validate");
    }

    init() {
      this.modal = this.$element.modal(this.modalOptions);
      this.$element.modal("hide");
      this.bindEvents();
    }

    bindEvents() {
      $(document).on(E.Events.Map.new.complete, (_e, resource) => {
        if (
          resource.shape &&
          resource.shape.properties &&
          resource.shape.properties.referenceId !== undefined
        ){
          return;
        }
        this.$element.modal("show");
        this.$element.data("uuid", resource.uuid);
      });

      this.$dismissButton.on("click", () => {
        const uuid = this.$element.data("uuid");
        if (uuid) {
          E.map.destroy(uuid, "edition");
          $(`li[data-uuid='${uuid}'] > .delete`).click()
        }
        this.$element.modal("hide");

        E.map._cartography.controls.get("shape_draw").getControl().disable();

        E.map._cartography.controls.get("shape_draw").getControl().enable();
      });

      this.$validateButton.on("click", () => {
        const uuid = this.$element.data("uuid");
        if (!uuid) {
          return;
        }
        const geojson = E.map.select(uuid, false, 'edition' , false).toGeoJSON();
        if (geojson) {
          E.map.destroy(uuid, "edition");
          const editionLayerGroup = E.map._cartography.getFeatureGroup({
            name: "edition",
          });
          editionLayerGroup.addData(geojson);
        } else {
          E.map.edit(uuid, "edition", {
            cancel: true,
          });
        }
        this.$element.modal("hide");
        E.map._cartography.controls.get("shape_draw").getControl().disable();
        E.map._cartography.controls.get("shape_draw").getControl().enable();

      });
    }
  }

  E.onDomReady(function () {
    const options = { backdrop: "static", keyboard: false };
    const $element = $("#draw-editing-modal");

    if ($element.length == 0) {
      return;
    }

    new DrawEditingModal($element, options).init();
  });
})(ekylibre, jQuery);