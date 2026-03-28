(function (E) {
  const centerMapToAddress = function (address) {
    const geocodingService = new E.GeocodingService()
    geocodingService.geocode(address).then(latLngObj => E.map.center(latLngObj) )
  };

  E.onDomReady(function () {
    document
      .querySelectorAll("input[data-address-autocomplete]")
      .forEach(function (element) {
        const country = element.dataset.country
        geocodingInput(element, country, centerMapToAddress);
      });
  });
})(ekylibre);
