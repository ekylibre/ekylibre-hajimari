// Markers selecting, unselecting or cutting the land parcels of the map
import L from 'leaflet';
import { state } from 'hajimari/state';

export function landParcelsOnEachFeature(feature, layer) {
    layer._controls = {};
    const gutter = 10;

    layer.options.selecting = {
      className: "leaflet-layer-selected",
    };
    // L.DomUtil.addClass(layer._path, "leaflet-no-pointer");
    const latlng = layer.polylabel();

    const removeInsertionMarker = function() {
      if (!layer._controls.selectMarker) {
        return;
      }
      layer._map.removeLayer(layer._controls.selectMarker);
      layer._controls.selectMarker.off("click");
      delete layer._controls.selectMarker;
      L.DomUtil.removeClass(layer._path, "leaflet-layer-editable");
    };

    const deletionMarker = function() {
      removeInsertionMarker();
      const pt = layer._map.latLngToContainerPoint(latlng);
      const className = "ghost-icon deletion-ghost-icon";
      layer._selectIcon = new L.GhostIcon({
        className: className,
        iconSize: [40, 40],
      });
      const offset = layer._selectIcon.options.iconSize[0] + gutter;
      const newPt = L.point([pt.x - offset / 2, pt.y]);
      const newLatLng = layer._map.containerPointToLatLng(newPt);
      layer._controls.selectMarker = L.marker(newLatLng, {
        icon: layer._selectIcon,
      });
      layer._controls.selectMarker.addTo(layer._map);
      layer._controls.selectMarker.on("click", function(e) {
        layer.fire("select");
        insertionMarker();
        cutMarker();
      });
    };

    const insertionMarker = function() {
      removeInsertionMarker();
      if (!layer._map) {
        return;
      }
      const pt = layer._map.latLngToContainerPoint(latlng);
      const className = "ghost-icon insertion-ghost-icon";
      layer._selectIcon = new L.GhostIcon({
        className: className,
        iconSize: [40, 40],
      });
      const offset = layer._selectIcon.options.iconSize[0] + gutter;
      const newPt = L.point([pt.x - offset / 2, pt.y]);
      const newLatLng = layer._map.containerPointToLatLng(newPt);
      layer._controls.selectMarker = L.marker(newLatLng, {
        icon: layer._selectIcon,
      });
      layer._controls.selectMarker.addTo(layer._map);
      L.DomUtil.addClass(layer._path, "leaflet-layer-editable");
      layer._controls.selectMarker.on("click", function(e) {
        layer.fire("select");
        deletionMarker();
        removeCutMarker();
      });
    };

    const removeCutMarker = function() {
      if (!layer._controls.cutMarker) {
        return;
      }
      layer._map.removeLayer(layer._controls.cutMarker);
      layer._controls.cutMarker.off("click");
      delete layer._controls.cutMarker;
    };

    const cutMarker = function() {
      let cutLatLng, cutPt, offset, pt;
      removeCutMarker();
      if (!layer._map) {
        return;
      }
      pt = layer._map.latLngToContainerPoint(latlng);
      layer._cutIcon = new L.GhostIcon({
        className: "ghost-icon cut-ghost-icon",
        iconSize: [40, 40],
      });
      offset = layer._cutIcon.options.iconSize[0] + gutter;
      cutPt = L.point([pt.x + offset / 2, pt.y]);
      cutLatLng = layer._map.containerPointToLatLng(cutPt);
      layer._controls.cutMarker = L.marker(cutLatLng, {
        icon: layer._cutIcon,
      });
      layer._controls.cutMarker.addTo(layer._map);
      return layer._controls.cutMarker.on("click", function(e) {
        const cartography = state.map._cartography;
        // layer.controls.enabled = false;
        cartography.addControl("shape_cut");
        cartography.controls
          .get("shape_cut")
          .getControl()
          ._handler.activate(layer.feature.properties.uuid);
      });
    };

    const _on_add = function() {
      if (!layer.options.initialized) {
        if (layer.onBuild && layer.onBuild.constructor.name === "Function") {
          layer.onBuild();
        }
        layer.options.initialized = true;
      }
      // if (!(layer.controls && layer.controls.enabled)) {
      //   return;
      // }
      if (layer.selected) {
        layer.setStyle({ className:"leaflet-layer-selected"})
        deletionMarker();
      } else {
        if (layer.feature.properties.activityId == null) {
          insertionMarker();
          cutMarker();
        }
      }
    };

    const _on_movestart = function() {
      removeInsertionMarker();
      removeCutMarker();
    };
    const _on_remove = function() {
      if (layer.controls && layer.controls.enabled) {
        layer.controls.enabled = false;
      }
      removeInsertionMarker();
      removeCutMarker();
    };

    const _addHookToMap = function() {
      layer._map.on("movestart", _on_movestart, this);
      layer._map.on("moveend", _on_add, this);  
    }

    layer.on("add", _on_add, this);
    layer.on("refresh", _on_add, this);
    layer.on("add", _addHookToMap, this);
    layer.on("remove", _on_remove, this);
    layer.on(L.Selectable.Event.Layer.UNSELECT, function(e) {
      insertionMarker();
      cutMarker();
    });
}
