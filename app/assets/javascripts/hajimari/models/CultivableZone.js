// Cultivable zone added on the map (from Cartography objects)
export class CultivableZone {
    constructor(uuid, referenceId, cityName, nature, area, geojsonShape) {
        this.uuid = uuid;
        this.referenceId = referenceId;
        this.cityName = cityName;
        this.nature = nature;
        this.area = area;
        this.geojsonShape = geojsonShape;
    }

    static fromCartographyObj(cartographyObj) {
        const { type, geometry, properties } = cartographyObj.shape;
        return new this(
            properties.uuid,
            properties.referenceId,
            properties.cityName,
            properties.nature,
            cartographyObj.area,
            { type, geometry },
        );
    }

    get defaultName() {
        return (this.cityName || '').toLowerCase();
    }

    get area_in_ha() {
        return (this.area / 10000).toFixed(2);
    }
}
