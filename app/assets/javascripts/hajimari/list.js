(function(E, $) {
  class HajimariList {
    constructor(element, template) {
      this.element = element;
      this.actions = JSON.parse(element.dataset.jsHajimariListActions);
      this.mode = element.dataset.jsHajimariListMode
    }

    init() {
      this.element
        .querySelectorAll("li[data-list-item-id]")
        .forEach((itemElement) => this.bindEventOnItemElement(itemElement));
    }

    bindEventOnItemElement(itemElement) {
      const itemId = itemElement.dataset.listItemId;
      const layerIds = JSON.parse(itemElement.dataset.layerIds);

      if (this.actions.includes("center")) {
        itemElement
          .querySelector(".target")
          .addEventListener("click", function() {
            E.map.centerLayer(layerIds[0], true, "edition");
          });
      }

      if (this.actions.includes("delete")) {
        const list = this
        itemElement
          .querySelector(".delete")
          .addEventListener("click", function() {
            $.ajax({
              url: `${list.mode}/${itemId}`,
              method: "delete",
              success: function(response) {
                if (list.mode == 'land-parcels'){
                  if (response.activity_area == null){
                    this.closest('ul').parentElement.remove()
                  }else{
                    this.closest('ul').parentElement.querySelector('.surface').innerHTML = response.activity_area
                  }     
                } 
                layerIds.forEach((layerId) =>
                  E.map.destroy(layerId, "edition")
                );
                E.mapPanel.updateCounter(response.counter);
                this.parentElement.remove();
              },
              context: this,
            });
          });
      }
    }
  }

  E.onDomReady(function() {
    document
      .querySelectorAll("[data-js-hajimari-list-init]")
      .forEach(function(element) {
        new HajimariList(element).init();
      });
  });
})(ekylibre, jQuery);
