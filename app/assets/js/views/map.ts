import type { ViewFn } from "@icelab/defo";
import * as L from "leaflet";
import markerIcon from "leaflet/dist/images/marker-icon.png";
import markerIcon2x from "leaflet/dist/images/marker-icon-2x.png";
import markerShadow from "leaflet/dist/images/marker-shadow.png";

// Point the default marker icon at the bundled images.
L.Icon.Default.mergeOptions({
  iconRetinaUrl: markerIcon2x,
  iconUrl: markerIcon,
  shadowUrl: markerShadow,
});

export type Pin = {
  lat: number;
  lng: number;
  label: string;
  url?: string;
};

type Bounds = { south: number; north: number; west: number; east: number };

type Props = {
  // The tile source from the app's view context (see `app/views/context.rb`). The attribution is
  // HTML, as Leaflet expects.
  tiles: { url: string; attribution: string };
  pins: Pin[];
  // An area to show, in place of fitting the map to the pins.
  bounds?: Bounds;
  // When true, the map has one pin, and the person can drag it or click the map to move it. Each
  // move sends a `MOVE_EVENT` from the map's element, with the new point.
  movable?: boolean;
};

// The event a movable map sends when the person moves its pin. It bubbles.
export const MOVE_EVENT = "map:move";
export type MoveDetail = { lat: number; lng: number };

// The zoom for a map with one pin, and the closest zoom when the map fits many pins.
const PIN_ZOOM = 16;

// Builds the popup through the DOM, so the label is always text and never markup.
const popupContent = ({ label, url }: Pin): HTMLElement => {
  const content = document.createElement("div");
  const heading = document.createElement("h3");

  if (url) {
    const link = document.createElement("a");
    link.href = url;
    link.textContent = label;
    heading.append(link);
  } else {
    heading.textContent = label;
  }

  content.append(heading);
  return content;
};

// About a centimeter. Points closer than this are the same point.
const samePoint = (a: L.LatLng, b: L.LatLng) =>
  Math.abs(a.lat - b.lat) < 1e-7 && Math.abs(a.lng - b.lng) < 1e-7;

// A map with pins. With `movable`, the props can change (defo calls `update` when the element's
// `data-defo-map` attribute changes), and the map, its tiles, and its pin stay in place: only a pin
// that moves somewhere new moves the view.
export const mapViewFn: ViewFn<Props> = (node: HTMLElement, initialProps: Props) => {
  const map = L.map(node);
  let props = initialProps;
  let markers: L.Marker[] = [];

  L.tileLayer(props.tiles.url, { attribution: props.tiles.attribution }).addTo(map);

  const showAll = () => {
    if (props.bounds) {
      const { south, north, west, east } = props.bounds;
      map.fitBounds([
        [south, west],
        [north, east],
      ]);
    } else if (markers.length === 1) {
      map.setView(markers[0].getLatLng(), PIN_ZOOM);
    } else if (markers.length > 1) {
      map.fitBounds(L.featureGroup(markers).getBounds(), { padding: [24, 24], maxZoom: PIN_ZOOM });
    }
  };

  const moveTo = (position: L.LatLng) => {
    markers[0]?.setLatLng(position);
    const detail: MoveDetail = { lat: position.lat, lng: position.lng };
    node.dispatchEvent(new CustomEvent(MOVE_EVENT, { bubbles: true, detail }));
  };

  const addMarkers = () => {
    markers = props.pins.map((pin) => {
      if (props.movable) {
        const marker = L.marker([pin.lat, pin.lng], { draggable: true, alt: "The cafe’s pin" });
        marker.on("dragend", () => moveTo(marker.getLatLng()));
        return marker.addTo(map);
      }
      return L.marker([pin.lat, pin.lng], { alt: pin.label }).bindPopup(popupContent(pin)).addTo(map);
    });
  };

  const onClick = (event: L.LeafletMouseEvent) => {
    if (props.movable && markers.length === 1) moveTo(event.latlng);
  };

  addMarkers();
  showAll();
  map.on("click", onClick);

  return {
    update: (nextProps: Props) => {
      const previous = markers;
      props = nextProps;

      // A movable map keeps its pin. The view moves only when the pin is somewhere new, and not
      // when it is where the person just put it.
      if (props.movable && previous.length === 1 && props.pins.length === 1) {
        const marker = previous[0];
        const next = L.latLng(props.pins[0].lat, props.pins[0].lng);
        if (!samePoint(marker.getLatLng(), next)) {
          marker.setLatLng(next);
          showAll();
        }
        return;
      }

      previous.forEach((marker) => marker.remove());
      addMarkers();
      showAll();
    },
    destroy: () => {
      map.remove();
    },
  };
};
