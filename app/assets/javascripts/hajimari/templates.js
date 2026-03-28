(function(E, $) {
  E.hajimari.templates = {}

  E.hajimari.templates.cultivableZoneFormInputs = function(obj,id) {
    obj.name = obj.defaultName + '_' + id

    return `<li class='inputs' data-uuid='${id}' data-referenceid='${obj.referenceId}'>
              <div class='target action'>
                <i class="picto picto-crosshairs"></i>
              </div>
              <input type='hidden' name='cultivable_zones[${id}[internal_id]]' value='${obj.uuid}'>
              <input type='text' name='cultivable_zones[${id}[name]]' class='name-input' value='${obj.name}' data-name > <!-- pattern='[a-z0-9\\s]' maxlength=30 title='hello' -->
              <input type='hidden' name='cultivable_zones[${id}[geojson_shape]]' value='${JSON.stringify(obj.geojsonShape)}'>
              <input type='hidden' name='cultivable_zones[${id}[nature]]' value='registered_graphic_parcel'>
              <input type='hidden' name='cultivable_zones[${id}[registered_crop_zone_id]]' value='${obj.referenceId}'>
              <input type='hidden' name='cultivable_zones[${id}[area]]' value='${obj.area}'>
              <div class='surface'><span id='area'>${obj.area_in_ha}</span> ha</div>
              <div class='action edit'></div>
              <div class='action delete'>
                <i class="picto picto-remove"></i>
              </div>
            </li>`;
  };

  E.hajimari.templates.cultivableZoneForm = function(mode) {
    return `<form id="cultivable-zone-form-list-${mode}" action="/first-run/cultivable-zones/create_many" method="post" data-remote>
      </form>`;
  };

  E.hajimari.templates.landParcelInput = function(obj) {
    const form = 'new-vegetal-acitvity-form'

    return `<li class='inputs' data-uuid='${obj.uuid}'>
              <div class='target action'>
                <i class="picto picto-crosshairs"></i>
              </div>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[internal_id]]' value='${obj.uuid}'>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[name]]' class='name-input' value='${obj.name}' data-name > <!-- pattern='[a-z0-9\\s]' maxlength=30 title='hello' -->
              <div class='name'>${obj.name}</div>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[shape]]' value='${JSON.stringify(obj.geojsonShape)}'>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[id]]' value='${obj.uuid}'>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[nature]]' value='${obj.nature}'>
              <input type='hidden' form='${form}' name='land_parcels[${obj.uuid}[area]]' value='${obj.area}'>
              <div class='surface'>
                <span id='area'>${obj.area_in_ha}</span> ha
              </div>
              <div class='action edit'></div>
              <div class='action delete'>
                <i class="picto picto-remove"></i>
              </div>
            </li>`;
  };

  E.hajimari.templates.plotsSplitForm = function(parent) {
    return `<form action='/first-run/land-parcels/${parent.uuid}/split' id='split-form' data-remote='true' data-old-uuid='${parent.uuid}' data-old-name='${parent.name}' method='post'></form>`;
  };
  
  E.hajimari.templates.plotsSplitItem = function(parent, obj) {
    obj.name = `${parent.name} ${obj.num}`;
    const escapedName = $("<div></div>").text(obj.name).html();
    return `<li class='content ${obj.color}' data-number='${obj.num}'> 
              <div class='number'>
                <div class='number-content'>${obj.num}</div> 
              </div> 
              <input type='hidden' name='plots[${obj.num}[name]]'  value=\"${escapedName}\"> <!-- data-name pattern='^[a-z0-9\\s]*$' maxlength=30 -->
              <input type='hidden' name='plots[${obj.num}[area]]' value=${obj.area}> 
              <input type='hidden' name='plots[${obj.num}[shape]]' value='${(JSON.stringify(obj.shape))}'>
                <div class='name'>${escapedName}</div>
                <div class='surface'>${((obj.area / 10000).toFixed(2))} ha</div>
                <div class='perimeter'>${((obj.perimeter / 1000).toFixed(2))} km</div> 
            </li>`;
  };

  E.hajimari.templates.buildingsFormInputs = function(obj,id) {
    obj.name = obj.defaultName + '_' + id

    return `<li class='inputs' data-uuid='${id}' data-referenceid='${obj.referenceId}'>
              <div class='target action'>
                <i class="picto picto-crosshairs"></i>
              </div>
              <input type='hidden' name='buildings[${id}[internal_id]]' value='${obj.uuid}'>
              <input type='text' name='buildings[${id}[name]]' class='name-input' value='${obj.name}' data-name > <!-- pattern='[a-z0-9\\s]' maxlength=30 title='hello' -->
              <input type='hidden' name='buildings[${id}[geojson_shape]]' value='${JSON.stringify(obj.geojsonShape)}'>
              <input type='hidden' name='buildings[${id}[registered_building_id]]' value='${obj.referenceId}'>
              <input type='hidden' name='buildings[${id}[area]]' value='${obj.area}'>
              <div class='surface'><span id='area'>${obj.area}</span> m2</div>
              <div class='action edit'></div>
              <div class='action delete'>
                <i class="picto picto-remove"></i>
              </div>
            </li>`;
  };

  E.hajimari.templates.buildingForm = function(mode) {
    return `<form id="building-form-list-${mode}" action="/first-run/buildings/create_many" method="post" data-remote></form>`;
  };
  E.hajimari.templates.error = function(errors){
    return `<div class="alert alert-danger">
              <ul>
                ${errors.map( (error) => `<li>${error}</li>`).join('')}
              </ul>
            </div>`
  }


})(ekylibre, jQuery);
