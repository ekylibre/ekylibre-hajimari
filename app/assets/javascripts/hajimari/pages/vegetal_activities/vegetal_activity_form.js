(function(E, $) {
  const masterProductionService = new E.MasterProductionService();
  const DEFAULT_VITI_PRODUCTION = 'vine'

  class VegetalActivityForm {
    constructor($formElement) {
      this.$formElement = $formElement;
      this.$familyInput = this.$formElement.find("#hajimari_vegetal_activity_family")
      this.$productionNatureInput = this.$formElement
        .find("#hajimari_vegetal_activity_production_reference_name")
        .first();
      this.$productionCycleInput = this.$formElement.find("#hajimari_vegetal_activity_production_cycle");

      this.fpStartedOn = this.$formElement
        .find("input#hajimari_vegetal_activity_production_started_on")
        .get(0)._flatpickr;
      this.fpStoppedOn = this.$formElement
        .find("input#hajimari_vegetal_activity_production_stopped_on")
        .get(0)._flatpickr;
    }

    renderErrors(errors){
      const errorContainerElement = document.querySelector('#errors')
      if (errorContainerElement.childElementCount > 0) {
        errorContainerElement.children[0].remove()
      }
      this.$formElement.parent().parent()[0].scrollIntoView();
      errorContainerElement.insertAdjacentHTML('afterbegin',E.hajimari.templates.error(errors))
    }

    init() {
      this.$familyInput.on("change", (event) => {
        if (event.target.value == "vine_farming"){
          this.$productionNatureInput.selector('value', DEFAULT_VITI_PRODUCTION, true)
        }
      })

      this.$productionCycleInput.on("change", (event) => {
        if (event.target.value === "annual") {
          this.resetPerenialInputs();
        } else {
          const $productionStoppedOnYear = $(
            "select#hajimari_vegetal_activity_production_stopped_on_year"
          );
          $productionStoppedOnYear.val(0);
          $productionStoppedOnYear.addClass("disabled");
        }
      });

      this.$productionNatureInput.on(
        "selector:change selector:cleared",
        (_event, _selectedElement, was_initializing) => {
          if (!was_initializing) {
            this.onProductionNatureChange();
          }
        }
      );
    }

    onProductionNatureChange() {
      const productionNaturesId = this.$productionNatureInput.next().val();
      if (productionNaturesId == null) {
        return;
      } else {
        this.reset();
        masterProductionService
          .get(productionNaturesId)
          .then((productionNature) => {
            if (
              productionNature.started_on_year != null &&
              productionNature.stopped_on_year != null &&
              productionNature.started_on &&
              productionNature.stopped_on
            ) {
              this.setProductionPeriod(
                productionNature.started_on,
                productionNature.stopped_on,
                productionNature.started_on_year,
                productionNature.stopped_on_year
              );
            }

            if (productionNature.cycle) {
              this.setProductionCycle(productionNature.cycle);
            }
          });
      }
    }

    reset() {
      this.resetPerenialInputs();
      this.setProductionPeriod();
    }

    resetPerenialInputs() {
      const $productionStoppedOnYear = $(
        "select#hajimari_vegetal_activity_production_stopped_on_year"
      );
      if ($productionStoppedOnYear.hasClass("disabled")) {
        $productionStoppedOnYear.removeClass("disabled");
      }
    }

    setProductionPeriod(startedOn, stoppedOn, startedOnYear, stoppedOnYear) {
      this.fpStartedOn.setDate(startedOn);
      this.fpStoppedOn.setDate(stoppedOn);
      $("select#hajimari_vegetal_activity_production_started_on_year").val(startedOnYear);
      $("select#hajimari_vegetal_activity_production_stopped_on_year").val(stoppedOnYear);
      $("select#hajimari_vegetal_activity_production_stopped_on_year").trigger("change");
    }

    setProductionCycle(type) {
      const $productionCycleInput = $("#hajimari_vegetal_activity_production_cycle");
      $productionCycleInput.val(type)
      $productionCycleInput.trigger("change");
    }

  }

  function initForm() {
    const $formElement = $("form#new-vegetal-acitvity-form");
    if ($formElement.length === 0) {
      return;
    }
    E.vegetalActivityForm = new VegetalActivityForm($formElement)
    E.vegetalActivityForm.init();
  }

  E.onDomReady(function() {
    initForm();
  });
})(ekylibre, jQuery);
