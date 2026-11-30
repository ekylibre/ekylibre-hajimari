// Building divisions step: divisions (levels) of the current building drawn
// with the core map editor, saved on each change (compute action), listed
// in the action menu (former draw.coffee)
import { onPage } from 'hajimari/events';
import { MapEditorActionMenu } from 'hajimari/map_editor_action_menu';
import { hideModal, showModal } from 'lib/ekylibre_modal';
import { mapEditorFor } from 'lib/map_editor';
import { widgetFor } from 'lib/widget';

function csrfToken() {
    const meta = document.querySelector('meta[name=csrf-token]');
    return meta ? meta.content : '';
}

function present(object) {
    return object != null && typeof object === 'object' && Object.keys(object).length > 0;
}

function jsonData(element, name) {
    const value = element.dataset[name];
    if (value == null || value === '') return null;
    try {
        return JSON.parse(value);
    } catch (_error) {
        return null;
    }
}

function setUp(element, signal) {
    const menu = new MapEditorActionMenu(element);
    let editor = null;

    const updateMap = () => {
        if (!editor || !element.value) return;
        let newShapes;
        try {
            newShapes = JSON.parse(element.value);
        } catch (_error) {
            return;
        }
        if (!newShapes) return;

        const body = new URLSearchParams();
        body.append('shape', JSON.stringify(newShapes));
        Object.entries(jsonData(element, 'attributes') || {}).forEach(([key, value]) => body.append(`attributes[${key}]`, value ?? ''));
        fetch(element.dataset.computeUrl, {
            method: 'POST',
            body,
            headers: { Accept: 'application/json', 'X-CSRF-Token': csrfToken(), 'X-Requested-With': 'XMLHttpRequest' },
            credentials: 'same-origin',
        }).catch(() => {});
    };

    const onLoaded = () => {
        if (editor) return;
        editor = mapEditorFor(element);
        if (!editor) return;
        const capGeojson = jsonData(element, 'capGeojson');
        const geojson = jsonData(element, 'firstrunGeojson');
        const companyCentroid = jsonData(element, 'defaultCenter');

        if (present(capGeojson)) editor.show(capGeojson);
        if (present(geojson)) editor.edit(geojson);
        if (present(capGeojson)) editor.view('show');
        if (present(geojson)) editor.view('edit');
        if (companyCentroid) editor.view({ center: companyCentroid });

        updateMap();
    };

    const options = { signal };
    element.addEventListener('mapeditor:loaded', onLoaded, options);
    element.addEventListener('mapchange', updateMap, options);
    element.addEventListener('mapeditor:feature_add', (event) => menu.insert(event.detail), options);
    element.addEventListener('mapeditor:feature_update', (event) => {
        menu.update(event.detail);
        if (editor) editor.update();
    }, options);
    element.addEventListener('mapeditor:feature_delete', (event) => menu.removeFromGeoJSON(event.detail), options);
    element.addEventListener('mapeditoractionmenu:feature_select', (event) => {
        if (!editor) return;
        const layer = editor.findLayer(event.detail.dataset.internalId);
        if (layer !== undefined) editor.navigateToLayer(layer);
    }, options);
    element.addEventListener('mapeditoractionmenu:feature_update', (event) => {
        if (!editor) return;
        const { item, value, type } = event.detail;
        if (type === 'level') editor.updateFeature(item.dataset.internalId, 'level', value);
        if (type === 'storage zone container') editor.updateFeature(item.dataset.internalId, 'storage_zone_container', value);
        editor.update();
    }, options);
    element.addEventListener('mapeditoractionmenu:feature_remove', (event) => {
        if (!editor) return;
        const item = event.detail;
        const modal = document.getElementById('delete-shape');
        const layer = editor.findLayer(item.dataset.internalId);
        if (layer) editor.navigateToLayer(layer);
        if (!modal) return;

        const confirm = modal.querySelector("[data-action='delete']");
        const onConfirm = (clickEvent) => {
            clickEvent.preventDefault();
            if (layer !== undefined) editor.removeLayer(layer);
            menu.remove(item);
            editor.update();
            hideModal(modal);
        };
        confirm.addEventListener('click', onConfirm, { once: true });
        modal.addEventListener('hidden.bs.modal', () => confirm.removeEventListener('click', onConfirm), { once: true });
        showModal(modal);
    }, options);

    // The map editor may be set up (by its Stimulus controller) before
    if (widgetFor(element, 'mapeditor')) onLoaded();
}

onPage((signal) => {
    document.querySelectorAll('input.hajimari_step_form[data-map-editor]').forEach((element) => setUp(element, signal));
});
