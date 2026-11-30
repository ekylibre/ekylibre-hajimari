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

    get defaultName() {
        return 'Bâtiment';
    }
}
