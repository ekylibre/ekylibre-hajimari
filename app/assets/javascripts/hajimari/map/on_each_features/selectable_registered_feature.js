// Ghost markers adding (or removing) a registered shape to the edition layer
import L from 'leaflet';
import _ from 'lodash';
import { MapEvents, emit } from 'hajimari/events';
import { state } from 'hajimari/state';

export function selectableRegisteredFeature(_feature, layer) {
      const deletionMarker = function() {
        var className;
        className = "ghost-icon deletion-ghost-icon";
        layer._ghostIcon = new L.GhostIcon({
          className: className,
          iconSize: [40, 40],
        });
        layer._ghostMarker = L.marker(layer.getCenter(), {
          icon: layer._ghostIcon,
        });
        layer._childLayer = state.map._cartography
          .getFeatureGroup({
            name: "edition",
          })
          .getLayers()
          .pop();
        layer._childLayer.on("remove", function(e) {
          return layer._ghostMarker.fire("click");
        });
        layer._ghostMarker.on("click", function(e) {
          layer._ghostMarker.off("click");
          layer.selected = false;
          emit(MapEvents.new.cancel, {
            uuid: layer._childLayer.feature.properties.uuid,
            referenceId: layer.feature.properties.id,
          });
          layer._map.removeLayer(layer._ghostMarker);
          layer._map.removeLayer(layer._childLayer);
          delete layer._ghostIcon;
          delete layer._childLayer;
          return insertionMarker();
        });
        return layer._ghostMarker.addTo(layer._map);
      };

      const insertionMarker = function() {
        var className;
        className = "ghost-icon insertion-ghost-icon";
        className +=
          layer.feature &&
          layer.feature.properties &&
          layer.feature.properties.intersected
            ? " warning"
            : "";
        layer._ghostIcon = new L.GhostIcon({
          className: className,
          iconSize: [40, 40],
        });
        layer._ghostMarker = L.marker(layer.getCenter(), {
          icon: layer._ghostIcon,
        });
        layer._ghostMarker.on("click", function(e) {
          var base, clone;
          clone = _.cloneDeep(layer.toGeoJSON(17));
          (base = clone.properties).style || (base.style = {});
          clone.properties.style.color = "#44B51B";
          clone.properties.style.opacity = 0.35;
          layer.selected = true;
          clone.properties.referenceId = clone.properties.id;
          delete clone.properties.id;
          delete clone.properties.uuid;
          layer._map.fire(L.Draw.Event.CREATED, {
            layer: clone,
          });
          layer._ghostMarker.off("click");
          layer._map.removeLayer(layer._ghostMarker);
          delete layer._ghostIcon;
          deletionMarker();
        });
        layer._ghostMarker.addTo(layer._map);
        layer.addTo(layer._map);
      };

      layer.on("add", function(e) {
        insertionMarker();
        if (
          state.map.backupSelectedIds.indexOf(layer.feature.properties.id) !== -1
        ) {
          layer._ghostMarker.fire("click");
        }
      });

      layer.on("remove", function(e) {
        if (layer._ghostMarker) {
          layer._map.removeLayer(layer._ghostMarker);
          layer._ghostMarker.off("click");
        }
        if (!!layer._childLayer) {
          layer._map.removeLayer(layer._childLayer);
        }
      });
}
  