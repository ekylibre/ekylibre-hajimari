// Address inputs centering the map on the chosen address
import { geocodingInput } from 'components/geocodingInput';
import { GeocodingService } from 'services/GeocodingService';
import { onPage } from 'hajimari/events';
import { state } from 'hajimari/state';

function centerMapToAddress(address) {
    new GeocodingService().geocode(address).then((latLng) => {
        if (state.map) state.map.center(latLng);
    });
}

onPage(() => {
    document.querySelectorAll('input[data-address-autocomplete]').forEach((element) => {
        geocodingInput(element, element.dataset.country, centerMapToAddress);
    });
});
