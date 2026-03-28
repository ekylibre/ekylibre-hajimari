(function (E) {
  E.onDomReady(function () {
    document
      .querySelectorAll("[data-js-init-form-list='cultivable-zone']")
      .forEach(function (element) {
        new E.hajimari.FormList(
          element,
          E.hajimari.templates.cultivableZoneForm,
          E.hajimari.templates.cultivableZoneFormInputs,
          element.dataset.jsMode,
          E.hajimari.CultivableZone
        ).init();
      });

    document
      .querySelectorAll("[data-js-init-map-panel='cultivable-zone']")
      .forEach(function (element) {
        E.mapPanel = new E.hajimari.MapPanel(element, {
          rpg: new E.hajimari.RpgMode(),
        });
        E.mapPanel.init();
      });
  });
})(ekylibre);
