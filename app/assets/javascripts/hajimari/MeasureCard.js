// Area and perimeter of the shape being drawn (drawing modals)
import { MapEvents, listen, onPage } from 'hajimari/events';

class MeasureCard {
    constructor(element) {
        this.element = element;
    }

    updateSurface(value) {
        this.element.querySelector('.surface .value').textContent = `${value} ha`;
    }

    updatePerimeter(value) {
        this.element.querySelector('.perimeter .value').textContent = `${value} km`;
    }

    bindEvents() {
        listen(MapEvents.shapeDraw.draw, (obj) => {
            const area = Number.isNaN(Number(obj.measure.area)) ? 0.0 : (obj.measure.area / 10000).toFixed(2);
            this.updateSurface(area);
            this.updatePerimeter((obj.measure.perimeter / 1000).toFixed(2));
        });

        listen(MapEvents.shapeDraw.edit, (obj) => {
            this.updateSurface((obj.measure.extrapolatedArea / 10000).toFixed(2));
            this.updatePerimeter((obj.measure.perimeter / 1000).toFixed(2));
        });
    }
}

onPage(() => {
    document.querySelectorAll('[data-js-measure-card]').forEach((element) => new MeasureCard(element).bindEvents());
});
