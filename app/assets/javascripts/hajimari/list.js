// Lists of the shapes saved in the wizard files (show pages of the map
// steps): center the map on a shape, delete it
import { onPage } from 'hajimari/events';
import { state } from 'hajimari/state';

function csrfToken() {
    const meta = document.querySelector('meta[name=csrf-token]');
    return meta ? meta.content : '';
}

class HajimariList {
    constructor(element) {
        this.element = element;
        this.actions = JSON.parse(element.dataset.jsHajimariListActions || '[]');
        this.mode = element.dataset.jsHajimariListMode;
    }

    init() {
        this.element.querySelectorAll('li[data-list-item-id]').forEach((itemElement) => this.bindEventOnItemElement(itemElement));
    }

    bindEventOnItemElement(itemElement) {
        const itemId = itemElement.dataset.listItemId;
        const layerIds = JSON.parse(itemElement.dataset.layerIds);

        if (this.actions.includes('center')) {
            itemElement.querySelector('.target').addEventListener('click', () => {
                if (state.map) state.map.centerLayer(layerIds[0], true, 'edition');
            });
        }

        if (this.actions.includes('delete')) {
            const deleteElement = itemElement.querySelector('.delete');
            deleteElement.addEventListener('click', (event) => {
                event.preventDefault();
                fetch(`${this.mode}/${encodeURIComponent(itemId)}`, {
                    method: 'DELETE',
                    headers: { Accept: 'application/json', 'X-CSRF-Token': csrfToken(), 'X-Requested-With': 'XMLHttpRequest' },
                    credentials: 'same-origin',
                })
                    .then((response) => (response.ok ? response.json() : Promise.reject(response)))
                    .then((response) => {
                        if (this.mode == 'land-parcels') {
                            const activity = deleteElement.closest('ul').parentElement;
                            if (response.activity_area == null) {
                                activity.remove();
                            } else {
                                activity.querySelector('.surface').innerHTML = response.activity_area;
                            }
                            if (state.mapPanel && state.mapPanel.updateCounters) state.mapPanel.updateCounters(response);
                        } else if (state.mapPanel) {
                            state.mapPanel.updateCounter(response.counter);
                        }
                        if (state.map) layerIds.forEach((layerId) => state.map.destroy(layerId, 'edition'));
                        deleteElement.parentElement.remove();
                    })
                    .catch(() => {});
            });
        }
    }
}

onPage(() => {
    document.querySelectorAll('[data-js-hajimari-list-init]').forEach((element) => new HajimariList(element).init());
});
