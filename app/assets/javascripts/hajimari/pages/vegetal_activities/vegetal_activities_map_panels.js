(function(E, $) {
  class VegetalActivitiesMapPanel {
    constructor(element) {
      this.element = element;
      this.mode = undefined;
      this.setupModeButtons = element.querySelectorAll("[data-js-setup-mode]");
      this.zoomNotice = element.querySelector(".zoom-notice");
      this.wasFormFilled = false;
      this.wizardElement = this.element.querySelector(".wizard")
    }

    init() {
      this.element
        .querySelectorAll("[data-display='onInput']")
        .forEach((element) => {
          $(element).on("change", (_e) => {
            if (this.wasFormFilled !== this.isFormFilled) {
              if (this.isFormFilled) {
                this.enableLayerSelection();
                this.wizard.activeStep(1);
              } else {
                this.disableLayerSelection();
                this.wizard.disableStep(1);
              }
              this.wasFormFilled = this.isFormFilled;
            }
          });
        });
    }

    get wizard() {
      return this.wizardElement.wizard
    }

    enableLayerSelection() {
      E.map.landParcelsFeatureGroup.addTo(E.map.getMap());
    }

    disableLayerSelection() {
      E.map.landParcelsFeatureGroup.remove()
    }

    get isFormFilled() {
      return Array.from(
        this.element.querySelectorAll("[data-display='onInput']")
      ).every((element) => element.value.length > 0);
    }

    updateCounters(response) {
      this.element.querySelector(".panel-header .sub-title").innerHTML =
        response.counter;
      this.element.querySelector(
        "li#planned-surface-area div.surface"
      ).innerHTML = response.planned_surface_area;
    }
  }

  E.onDomReady(function() {
    document
      .querySelectorAll("[data-js-init-map-panel='vegetal-activities']")
      .forEach(function(element) {
        E.mapPanel = new VegetalActivitiesMapPanel(element);
        E.mapPanel.init();
      });
  });
})(ekylibre, jQuery);
