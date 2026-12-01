// Building added on the map (from Cartography objects)
export class Building {
    constructor(uuid, referenceId, area, geojsonShape) {
        this.uuid = uuid;
        this.referenceId = referenceId;
        this.area = area;
        this.geojsonShape = geojsonShape;
    }

    static fromCartographyObj(cartographyObj) {
        const { type, geometry, properties } = cartographyObj.shape;
        return new this(properties.uuid, properties.referenceId, cartographyObj.area, { type, geometry });
    }

    // Area displayed in the list, in whole square meters
    get area_in_m2() {
        return Math.round(this.area);
    }

    get defaultName() {
        return 'Bâtiment';
    }
}
