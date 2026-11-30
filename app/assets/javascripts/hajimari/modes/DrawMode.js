// Setup mode drawing the shapes by hand
import { MapEvents, listen } from 'hajimari/events';
import { state } from 'hajimari/state';

export class DrawMode {
    enable() {
        state.map.addControl('shape_draw');
        state.map._cartography.controls.get('shape_draw').getControl().enable();

        this.stopListening = listen(MapEvents.new.complete, (resource) => {
            state.map.edit(resource.uuid, 'edition');
        });

        return this;
    }

    disable() {
        if (state.map._cartography.controls.get('shape_draw')) {
            state.map._cartography.controls.get('shape_draw').getControl().disable();
            state.map.removeControl('shape_draw');
        }
        if (this.stopListening) this.stopListening();
    }
}
