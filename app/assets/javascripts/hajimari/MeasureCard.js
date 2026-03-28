(function (E, $) {
  class MeasureCard {
    constructor(element) {
      this.element = element;

    }

    updateSurface(value) {
      this.element.querySelector(".surface .value").textContent = `${value} ha`;
    }

    updatePerimeter(value) {
      this.element.querySelector(
        ".perimeter .value"
      ).textContent = `${value} km`;
    }

    bindEvents() {
       
      $(document).on(E.Events.Map.shapeDraw.draw, (_e, obj) => {
        let area;
        if (isNaN(obj.measure.area)) {
          area = 0.0;
        } else {
          area = (obj.measure.area / 10000).toFixed(2);
        }
        const perimeter = (obj.measure.perimeter / 1000).toFixed(2);
        this.updateSurface(area)
        this.updatePerimeter(perimeter)
      });

      $(document).on(E.Events.Map.shapeDraw.edit, (_e, obj) => {
        const area = (obj.measure.extrapolatedArea / 10000).toFixed(2);
        const perimeter = (obj.measure.perimeter / 1000).toFixed(2);
        this.updateSurface(area)
        this.updatePerimeter(perimeter)
      });
    }
  }

  E.onDomReady(function () {
    document
      .querySelectorAll("[data-js-measure-card]")
      .forEach(function (element) {
        new MeasureCard(element).bindEvents();
      });
  });
})(ekylibre, jQuery);
