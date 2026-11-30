// Telepac step: the file is sent as soon as it is chosen (remote form, the
// Turbo Stream response replaces the form), with the campaign guessed from
// the file name
import { onPage } from 'hajimari/events';

function guessCampaign(fileName) {
    const match = fileName.match(/(?:\D|^)(\d{4})\D/);
    return match && match[1] ? match[1] : null;
}

function askIfGuessedOk(campaign, selectedCampaign) {
    // eslint-disable-next-line no-alert
    return window.confirm(`Nous avons détecté que le fichier TéléPAC que vous avez fourni est possiblement de la campagne ${campaign} mais que vous avez selectionné ${selectedCampaign} pour l'import. Voulez-vous changer pour ${campaign}?`);
}

onPage((signal) => {
    document.addEventListener('change', (event) => {
        const input = event.target;
        if (!(input instanceof Element) || !input.matches('.telepac_upload_form input[type="file"]') || !input.files.length) return;

        const form = input.closest('form');
        const selectCampaign = document.getElementById('hajimari_telepac_upload_campaign');
        if (selectCampaign) {
            const availableCampaigns = [...selectCampaign.options].map((option) => `${option.value}`);
            const campaign = guessCampaign(input.files[0].name);
            const selectedCampaign = selectCampaign.value;
            if (campaign && availableCampaigns.includes(campaign) && selectedCampaign !== campaign && askIfGuessedOk(campaign, selectedCampaign)) {
                selectCampaign.value = campaign;
            }
        }

        const uploadingMessage = document.getElementById('uploading-msg');
        if (uploadingMessage) uploadingMessage.style.display = 'block';
        form.requestSubmit();
    }, { signal });
});
