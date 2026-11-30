// Cultivable zones step (new page): RPG parcels selection
import { onPage } from 'hajimari/events';
import { FormList } from 'hajimari/FormList';
import { MapPanel } from 'hajimari/MapPanel';
import { RpgMode } from 'hajimari/modes/RpgMode';
import { CultivableZone } from 'hajimari/models/CultivableZone';
import { state } from 'hajimari/state';
import { cultivableZoneForm, cultivableZoneFormInputs } from 'hajimari/templates';

onPage(() => {
    document.querySelectorAll("[data-js-init-form-list='cultivable-zone']").forEach((element) => {
        new FormList(element, cultivableZoneForm, cultivableZoneFormInputs, element.dataset.jsMode, CultivableZone).init();
    });

    document.querySelectorAll("[data-js-init-map-panel='cultivable-zone']").forEach((element) => {
        state.mapPanel = new MapPanel(element, { rpg: new RpgMode() });
        state.mapPanel.init();
    });
});
