// Events of the wizard maps and forms: bubbling CustomEvents dispatched on
// document, their data in event.detail (former jQuery events triggered with
// extra parameters)
import { dispatch } from 'lib/dom';

export const MapEvents = {
    initializing: 'ekylibre:map:events:initializing',
    ready: 'ekylibre:map:events:ready',
    new: {
        start: 'ekylibre:map:events:new:start',
        complete: 'ekylibre:map:events:new:complete',
        cancel: 'ekylibre:map:events:new:cancel',
        change: 'ekylibre:map:events:new:change',
    },
    shapeDraw: {
        start: 'ekylibre:map:events:shapeDraw:start',
        draw: 'ekylibre:map:events:shapeDraw:draw',
        edit: 'ekylibre:map:events:shapeDraw:edit',
        warn: 'ekylibre:map:events:shapeDraw:warn',
    },
    split: {
        start: 'ekylibre:map:events:split:start',
        complete: 'ekylibre:map:events:split:complete',
        cancel: 'ekylibre:map:events:split:cancel',
        change: 'ekylibre:map:events:split:change',
        select: 'ekylibre:map:events:split:select',
        cutting: 'ekylibre:map:events:split:cutting',
    },
    edit: {
        start: 'ekylibre:map:events:edit:start',
        complete: 'ekylibre:map:events:edit:complete',
        cancel: 'ekylibre:map:events:edit:cancel',
        change: 'ekylibre:map:events:edit:change',
    },
    select: {
        select: 'ekylibre:map:events:select:select',
        unselect: 'ekylibre:map:events:select:unselect',
        selected: 'ekylibre:map:events:select:selected',
        over: 'ekylibre:map:events:select:over',
        out: 'ekylibre:map:events:select:out',
    },
};

export const HajimariEvents = {
    splitForm: {
        success: 'ekylibre:hajimari:splitForm:success',
        error: 'ekylibre:hajimari:splitForm:error',
    },
};

// The listeners of a page are removed when the next page is loaded (Turbo
// visits following the XHR redirections of the wizard forms)
let page = new AbortController();
document.addEventListener('turbo:load', () => {
    page.abort();
    page = new AbortController();
}, true);

export function pageSignal() {
    return page.signal;
}

// Runs the callback on each page load with the signal of the page
export function onPage(callback) {
    document.addEventListener('turbo:load', () => callback(page.signal));
}

export function emit(name, detail) {
    dispatch(document, name, detail);
}

// Listens to an event on document until the next page, the handler gets
// (detail, event). Returns a function removing the listener.
export function listen(name, handler) {
    const listener = (event) => handler(event.detail, event);
    document.addEventListener(name, listener, { signal: page.signal });
    return () => document.removeEventListener(name, listener);
}
