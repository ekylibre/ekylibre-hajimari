(function(E) {
  class Wizard {
    constructor(element, options = {}) {
      const defaultOptions = {
        disableStep: true,
      };

      this.element = element;
      this.stepSelector = ".wizard-step";
      this.steps = {};
      this.options = Object.assign({}, defaultOptions, options);
    }

    init() {
      this.bindToElement()

      $(this.element)
        .find(`> ${this.stepSelector}`)
        .each((i, stepElement) => {
          this.steps[i] = stepElement;
        });
      if (this.options.disableStep) {
        Object.values(this.steps).forEach((_stepElement, i) => {
          if (i == 0) {
            return;
          }

          this.disableStep(i);
        });
      }
    }

    bindToElement(){
      this.element.wizard = this
    }

    disableStep(index) {
      $(this.steps[index])
        .find(".wizard-step-body")
        .slideUp();

      $(this.steps[index])
        .find(".wizard-step-header")
        .addClass("disabled");
    }

    activeStep(index) {
      $(this.steps[index])
        .find(".wizard-step-body")
        .slideDown();

      $(this.steps[index])
        .find(".wizard-step-header")
        .removeClass("disabled");
    }
  }

  E.onDomReady(function() {
    document.querySelectorAll(".wizard").forEach(function(element) {
      const dataSet = element.dataset;
      const dataSetOptions = (dataSet.hasOwnProperty('options') ? dataSet.options : undefined );
      let options;
      if (dataSetOptions != undefined) {
        options = JSON.parse(element.dataset.options);
      }
      E.wizard = new Wizard(element, options);
      E.wizard.init();
    });
  });

})(ekylibre);
