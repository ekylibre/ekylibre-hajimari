// Buildings step (new page): drawn or cadastral buildings
import { onPage } from 'hajimari/events';
import { FormList } from 'hajimari/FormList';
import { MapPanel } from 'hajimari/MapPanel';
import { DrawMode } from 'hajimari/modes/DrawMode';
import { RpgMode } from 'hajimari/modes/RpgMode';
import { Building } from 'hajimari/models/Building';
import { state } from 'hajimari/state';
import { buildingForm, buildingsFormInputs } from 'hajimari/templates';

onPage(() => {
    document.querySelectorAll("[data-js-init-form-list='building']").forEach((element) => {
        new FormList(element, buildingForm, buildingsFormInputs, element.dataset.jsMode, Building).init();
    });

    document.querySelectorAll("[data-js-init-map-panel='building']").forEach((element) => {
        state.mapPanel = new MapPanel(element, { draw: new DrawMode(), rpg: new RpgMode() });
        state.mapPanel.init();
    });
});
