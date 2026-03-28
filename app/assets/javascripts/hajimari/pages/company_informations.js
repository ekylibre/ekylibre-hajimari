(function (E, $) {
  "use strict";
  $(document).ready(function () {
    $("#company_born_at").datepicker({
      dateformat: "yy-mm-dd",
    });

    handleSirenInput();
  });

  // Hide siren input if the country is not France
  const handleSirenInput = function () {
    const franceValue = 'fr'
    const $countrySelector = $("#hajimari_welcome_country");
    if ($countrySelector.length == 0) {
      return;
    }

    const $sirenControl = $(".control-group.hajimari_welcome_siren_number");
    $countrySelector.on("change", (e) => {
      if (e.target.value !== franceValue) {
        $sirenControl.hide();
      } else {
        $sirenControl.show();
      }
    });
  };
})(ekylibre, jQuery);
