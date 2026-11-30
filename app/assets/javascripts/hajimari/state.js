// Objects shared by the wizard modules on the current page (former
// ekylibre.map, ekylibre.mapPanel… globals)
export const state = {
    map: null,
    mapPanel: null,
    vegetalActivityForm: null,
};

document.addEventListener('turbo:load', () => {
    state.map = null;
    state.mapPanel = null;
    state.vegetalActivityForm = null;
}, true);
