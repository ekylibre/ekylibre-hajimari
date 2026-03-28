(function (E, $) {
  class VegetalActivityFormList extends E.hajimari.FormList {
    init() {
      $(document).on(E.Events.Map.select.select, (_e, selected) => {
        const feature = E.map.select(
          selected.uuid,
          false,
          "land_parcels",
          false
        ).feature;
        const obj = this.resourceModel.fromGeojson(feature);
        this.addToForm(obj);
      });

      $(document).on(E.Events.Map.select.unselect, (_e, unselected) => {
        const feature = E.map.select(
          unselected.uuid,
          false,
          "land_parcels",
          false
        ).feature;
        const obj = this.resourceModel.fromGeojson(feature);
        this.removeFromForm(obj);
      });
    }

    bindEventOnItem(resource) {
      const itemElement = this.element.querySelector(
        `.inputs[data-${this.referenceProp}="${resource[this.referenceProp]}"]`
      );
      itemElement
        .querySelector(".target")
        .addEventListener("click", function () {
          E.map.centerLayer(resource.uuid, true, "cultivable_zones");
        });

      itemElement
        .querySelector(".delete")
        .addEventListener("click", function () {
          E.map.unselect(resource.uuid, "cultivable_zones");
        });

      this.element
        .querySelector(".delete-all")
        .addEventListener("click", () => {
          itemElement.querySelector(".delete").click();
        });
    }

    get formElement() {
      return this.element;
    }

    renderItem(item) {
      this.footerElement.insertAdjacentHTML(
        "beforebegin",
        this.formInputsTemplate(item, this.selected.length)
      );
    }
  }

  E.onDomReady(function () {
    document
      .querySelectorAll("[data-js-init-form-list='vegetal-activity']")
      .forEach(function (element) {
        new VegetalActivityFormList(
          element,
          null,
          E.hajimari.templates.landParcelInput,
          null,
          E.hajimari.LandParcel
        ).init();
      });
  });
})(ekylibre, jQuery);
