// Steps of a wizard (.wizard > .wizard-step), the next ones disabled until
// activated (disableStep option)
import { onPage } from 'hajimari/events';
import { slideDown, slideUp } from 'lib/dom';

export class Wizard {
    constructor(element, options = {}) {
        this.element = element;
        this.stepSelector = '.wizard-step';
        this.steps = {};
        this.options = { disableStep: true, ...options };
    }

    init() {
        this.element.wizard = this;
        [...this.element.children].filter((child) => child.matches(this.stepSelector)).forEach((stepElement, index) => {
            this.steps[index] = stepElement;
        });
        if (this.options.disableStep) {
            Object.keys(this.steps).forEach((index) => {
                if (index != 0) this.disableStep(index);
            });
        }
    }

    disableStep(index) {
        const step = this.steps[index];
        if (!step) return;
        step.querySelectorAll('.wizard-step-body').forEach((body) => slideUp(body));
        step.querySelectorAll('.wizard-step-header').forEach((header) => header.classList.add('disabled'));
    }

    activeStep(index) {
        const step = this.steps[index];
        if (!step) return;
        step.querySelectorAll('.wizard-step-body').forEach((body) => slideDown(body));
        step.querySelectorAll('.wizard-step-header').forEach((header) => header.classList.remove('disabled'));
    }
}

onPage(() => {
    document.querySelectorAll('.wizard').forEach((element) => {
        const options = element.dataset.options ? JSON.parse(element.dataset.options) : undefined;
        new Wizard(element, options).init();
    });
});
