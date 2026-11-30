// Welcome step: the SIREN number is asked in France only
import { onPage } from 'hajimari/events';

onPage(() => {
    const countrySelector = document.getElementById('hajimari_welcome_country');
    if (!countrySelector) return;

    const sirenControl = document.querySelector('.hajimari_welcome_siren_number');
    countrySelector.addEventListener('change', (event) => {
        if (sirenControl) sirenControl.style.display = event.target.value === 'fr' ? 'block' : 'none';
    });
});
