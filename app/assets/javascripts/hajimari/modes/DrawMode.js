// Setup mode drawing the shapes by hand
import { MapEvents, listen } from 'hajimari/events';
import { state } from 'hajimari/state';

export class DrawMode {
    enable() {
        state.map.startDrawing();

        this.stopListening = listen(MapEvents.new.complete, (resource) => {
            state.map.edit(resource.uuid, 'edition');
        });

        return this;
    }

    disable() {
        state.map.stopDrawing();
        if (this.stopListening) this.stopListening();
    }
}
