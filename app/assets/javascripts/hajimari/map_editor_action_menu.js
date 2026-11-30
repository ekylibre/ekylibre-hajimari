// Menu of the shapes of a map editor (building divisions step): level
// (or storage zone) of each shape, deletion (former ui.mapeditoractionmenu
// jQuery widget). Events dispatched on the map editor input with their data
// in detail: mapeditoractionmenu:feature_select (item),
// mapeditoractionmenu:feature_remove (item), mapeditoractionmenu:feature_update
// ({ item, value, type }).
import { dispatch } from 'lib/dom';

function escapeHTML(text) {
    const element = document.createElement('div');
    element.textContent = text == null ? '' : String(text);
    return element.innerHTML;
}

export class MapEditorActionMenu {
    constructor(element) {
        this.element = element;
        this.options = { box: { height: null, width: null }, customClass: '', ...JSON.parse(element.dataset.actionmenu || '{}') };
        this.menu = document.createElement('div');
        this.menu.className = `action-menu ${this.options.customClass || ''}`;
        element.after(this.menu);
        element.hajimariActionMenu = this;
        this.resize();
        dispatch(element, 'mapeditoractionmenu:loaded');
    }

    template(properties) {
        let html = `<div class='item' data-internal-id='${escapeHTML(properties.internal_id)}'>`;
        html += "<div class='actions'>";

        if (this.options.storageZones) {
            html += "<select data-action='change_storage_zone_container'><option></option>";
            this.options.storageZones.forEach((zone) => {
                const selected = zone.internal_id === parseInt(properties.storage_zone_container, 10) ? 'selected' : '';
                const level = Number.isNaN(parseInt(zone.level, 10)) ? '' : ` (${zone.level})`;
                html += `<option value='${escapeHTML(zone.internal_id)}' ${selected}>${escapeHTML(zone.name)}${escapeHTML(level)}</option>`;
            });
            html += '</select>';
        }

        if (this.options.multiLevels) {
            html += "<select data-action='change_level'><option></option>";
            const max = parseInt(this.options.multiLevels.maxLevel, 10);
            const min = parseInt(this.options.multiLevels.minLevel, 10);
            for (let level = max; level >= min; level -= 1) {
                const selected = level === parseInt(properties.level, 10) ? 'selected' : '';
                const label = level === 0 ? 'RDC' : `${this.options.multiLevels.levelLabel} ${level}`;
                html += `<option value='${level}' ${selected}>${escapeHTML(label)}</option>`;
            }
            html += '</select>';
        }

        if (this.options.button) html += "<button type='button' class='item_button'></button>";

        if (properties.removable === true) html += "<button class='close' data-action='delete'></button>";

        html += '</div>';
        html += `<div class='item-label'>${escapeHTML(properties.name || properties.id)}</div>`;
        html += '</div>';
        const container = document.createElement('div');
        container.innerHTML = html;
        return container.firstElementChild;
    }

    insert(geojson) {
        if (!geojson || !geojson.properties) return;

        const item = this.template(geojson.properties);
        this.menu.append(item);

        item.addEventListener('click', (event) => {
            const deleteButton = event.target.closest('[data-action="delete"]');
            if (deleteButton) {
                event.preventDefault();
                event.stopPropagation();
                dispatch(this.element, 'mapeditoractionmenu:feature_remove', item);
                return;
            }
            if (event.target.closest('select')) return;
            dispatch(this.element, 'mapeditoractionmenu:feature_select', item);
        });

        item.addEventListener('change', (event) => {
            const select = event.target.closest('select[data-action]');
            if (!select) return;
            event.preventDefault();
            const type = select.dataset.action === 'change_level' ? 'level' : 'storage zone container';
            dispatch(this.element, 'mapeditoractionmenu:feature_update', { item, value: select.value, type });
        });
    }

    findItem(internalId) {
        return [...this.menu.querySelectorAll('[data-internal-id]')].find((item) => item.dataset.internalId == internalId);
    }

    update(geojson) {
        if (!geojson || !geojson.properties) return;
        const item = this.findItem(geojson.properties.internal_id);
        if (!item) return;
        item.innerHTML = this.template(geojson.properties).innerHTML;
        item.classList.add('updated');
        setTimeout(() => item.classList.remove('updated'), 1000);
    }

    remove(item) {
        if (!item) return;
        item.classList.add('removed');
        setTimeout(() => item.remove(), 1000);
    }

    removeFromGeoJSON(geojson) {
        if (!geojson || !geojson.properties) return;
        this.remove(this.findItem(geojson.properties.internal_id));
    }

    resize() {
        const { box } = this.options;
        if (!box) return;
        if (box.height != null) this.menu.style.height = typeof box.height === 'number' ? `${box.height}px` : box.height;
        if (box.width != null) this.menu.style.width = typeof box.width === 'number' ? `${box.width}px` : box.width;
    }
}
