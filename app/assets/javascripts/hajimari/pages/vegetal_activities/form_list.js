// Land parcels selected on the map for the new vegetal activity
import { MapEvents, listen, onPage } from 'hajimari/events';
import { FormList } from 'hajimari/FormList';
import { LandParcel } from 'hajimari/models/LandParcel';
import { state } from 'hajimari/state';
import { landParcelInput } from 'hajimari/templates';

class VegetalActivityFormList extends FormList {
    init() {
        listen(MapEvents.select.select, (selected) => {
            const { feature } = state.map.select(selected.uuid, false, 'land_parcels', false);
            this.addToForm(this.resourceModel.fromGeojson(feature));
        });

        listen(MapEvents.select.unselect, (unselected) => {
            const { feature } = state.map.select(unselected.uuid, false, 'land_parcels', false);
            this.removeFromForm(this.resourceModel.fromGeojson(feature));
        });
    }

    bindEventOnItem(resource) {
        const itemElement = this.element.querySelector(`.inputs[data-${this.referenceProp}="${resource[this.referenceProp]}"]`);
        itemElement.querySelector('.target').addEventListener('click', () => {
            state.map.centerLayer(resource.uuid, true, 'cultivable_zones');
        });

        itemElement.querySelector('.delete').addEventListener('click', () => {
            state.map.unselect(resource.uuid, 'cultivable_zones');
        });
    }

    get formElement() {
        return this.element;
    }

    renderItem(item) {
        this.footerElement.insertAdjacentHTML('beforebegin', this.formInputsTemplate(item, this.selected.length));
    }
}

onPage(() => {
    document.querySelectorAll("[data-js-init-form-list='vegetal-activity']").forEach((element) => {
        new VegetalActivityFormList(element, null, landParcelInput, null, LandParcel).init();
    });
});
