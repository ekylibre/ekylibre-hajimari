(function (E, $) {
  E.onDomReady(function () {
    document
      .querySelectorAll("[data-js-init-form-list='building']")
      .forEach(function (element) {
        new E.hajimari.FormList(
          element,
          E.hajimari.templates.buildingForm,
          E.hajimari.templates.buildingsFormInputs,
          element.dataset.jsMode,
          E.hajimari.Building
        ).init();
      });

    document
      .querySelectorAll("[data-js-init-map-panel='building']")
      .forEach(function (element) {
        E.mapPanel = new E.hajimari.MapPanel(element, {
          draw: new E.hajimari.DrawMode(),
          rpg: new E.hajimari.RpgMode(),
        });
        E.mapPanel.init();
      });
  });
})(ekylibre, jQuery);
