(function (E) {
    E.hajimari.LandParcel = class LandParcel {
      constructor(uuid, name, nature, cultivableZoneId, area, geojsonShape, activityId ) {
        this.uuid = uuid;
        this.name = name;
        this.nature = nature;
        this.cultivableZoneId = cultivableZoneId;
        this.area = area;
        this.geojsonShape = geojsonShape;
        this.activityId = activityId
      }
  
      static fromGeojson(geojson) {
        const { type, geometry, properties } = geojson;
        return new this(
          properties.uuid,
          properties.name,
          properties.nature,
          properties.cultivableZoneId,
          properties.area,
          properties.activityId,
          { type, geometry }
        );
      }
  
      get area_in_ha() {
        return (this.area / 10000).toFixed(2);
      }
    };
  })(ekylibre);
  