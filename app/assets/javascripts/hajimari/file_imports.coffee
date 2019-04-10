((E, $) ->
  'use strict'

  $(document).ready ->
    $(".file-uploader").submit (e) ->
      $("#telepac-upload").hide()
      $("#uploading-msg").show()

    $(document).on 'ajax:success', '.file-remove', (e) ->
      $(e.currentTarget).closest('.file-slice').slideUp ->
        $(this).remove()
      false

    $(document).on 'change', 'form#telepac.file-uploader input[type="file"]', (event) ->
      $(this).closest('form').submit()

    $("#change-telepac-btn").click ->
      $(this).hide()
      $("#change-telepac-form").show()


    guess_campaign = (file_name) =>
      match = file_name.match /(?:\D|\A)(\d{4})\D/
      if match && match[1]
        match[1]
      else
        null

    ask_if_guessed_ok = (campaign, selected_campaign) =>
      confirm("Nous avons détecté que le fichier TéléPAC que vous avez fourni est possiblement de la campagne #{campaign} mais que vous avez selectionné #{selected_campaign} pour l'import. Voulez-vous changer pour #{campaign}?")

    console.log "ready"
    $(document.body).on 'change', '.telepac_upload_form input[type="file"]', (e) ->
      $select_campaign = $ '#hajimari_telepac_upload_campaign'
      available_campaigns = $select_campaign.find('option').get().map((e) => "" + e.value)
      valid_campaign = (campaign) => available_campaigns.indexOf(campaign) >= 0

      file_name = e.target.files[0].name
      campaign = guess_campaign file_name
      selected_campaign = $select_campaign.val()
      if campaign && valid_campaign(campaign) && selected_campaign != campaign && ask_if_guessed_ok(campaign, selected_campaign)
        $select_campaign.val(campaign)

      $('.telepac_upload_form').submit()

  return false

) ekylibre, jQuery
