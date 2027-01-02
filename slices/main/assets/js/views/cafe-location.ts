import type { ViewFn } from "@icelab/defo";
import { MOVE_EVENT, type MoveDetail } from "@app/js/views/map";
import { canFindPosition, findPosition } from "./use-location";

// Wait this long after the last key press before a lookup.
const PAUSE_MS = 600;

// Look up typed text only when it has at least this many characters.
const MIN_LENGTH = 3;

// Six decimal places is about ten centimetres.
const COORDINATE_DIGITS = 6;

// The map is a direct child of the panel (see `entries/location.html.erb`). This looks through the
// children, because `:scope > …` does not match the top-level elements of a `DocumentFragment`.
const findMap = (parent: ParentNode): HTMLElement | undefined =>
  Array.from(parent.children).find((child): child is HTMLElement => child.matches("[data-defo-map]"));

// The location panel for a new cafe on the entry form.
//
// As the person types the cafe's name and place, it fetches the panel (a map, the address we will
// save, and similar cafes) from the server, and puts it in the page. The server builds all of the
// panel's HTML; this view only moves it in.
//
// The pin lives in the form's hidden `cafe_lat` and `cafe_lng` inputs, so the post sends it. A pin
// move (from the map, or "My location") sets them, and changing the typed place clears them.
//
// When the person chooses a listed cafe in the panel, the form locks to it: one line names the cafe
// in place of the cafe fields, the cafe fields are disabled so the post leaves them out, and the
// form posts to that cafe's own entry route. "Change cafe" undoes all of this.
//
// Without JavaScript the panel never appears, and the form works without a pin.
//
// The panel element's `data-url` is the panel's URL. It answers with an HTML fragment.
export const cafeLocationViewFn: ViewFn<Record<string, never>> = (node: HTMLElement) => {
  const form = node.closest("form");
  const name = node.querySelector<HTMLInputElement>("input[name=cafe_name]");
  const place = node.querySelector<HTMLInputElement>("input[name=cafe_place]");
  const lat = node.querySelector<HTMLInputElement>("input[name=cafe_lat]");
  const lng = node.querySelector<HTMLInputElement>("input[name=cafe_lng]");
  const fields = node.querySelector<HTMLElement>("[data-location-fields]");
  const panel = node.querySelector<HTMLElement>("[data-location-panel]");
  const chosen = node.querySelector<HTMLElement>("[data-location-chosen]");
  const chosenLine = chosen?.querySelector<HTMLElement>("p");
  const chosenName = chosen?.querySelector("[data-location-chosen-name]");
  const chosenAddress = chosen?.querySelector("[data-location-chosen-address]");
  const changeButton = chosen?.querySelector("button");
  const url = panel?.dataset.url;
  if (!form || !name || !place || !lat || !lng || !fields || !panel || !url) return;
  if (!chosen || !chosenLine || !chosenName || !chosenAddress || !changeButton) return;

  const newCafeAction = form.getAttribute("action") ?? "";

  let timer: number | undefined;
  // Each lookup gets a number, so a response that arrives after a newer request is dropped.
  let latest = 0;
  let controller: AbortController | undefined;
  // The query of the panel on show, so the same query is not looked up twice.
  let shown = "";

  const hasPin = () => lat.value !== "" && lng.value !== "";

  const setPin = (point: MoveDetail | null) => {
    lat.value = point ? point.lat.toFixed(COORDINATE_DIGITS) : "";
    lng.value = point ? point.lng.toFixed(COORDINATE_DIGITS) : "";
  };

  // Puts the server's fragment in the panel. When the panel already has a map and the fragment has
  // one too, the map stays: it gets the fragment's props through its `data-defo-map` attribute, so
  // the tiles do not load again and the pin stays where the person put it. defo destroys a map only
  // when the map's own element is removed, which is why the map must be a direct child.
  const show = (html: string) => {
    const template = document.createElement("template");
    template.innerHTML = html;
    const fragment = template.content;

    const oldMap = findMap(panel);
    const newMap = findMap(fragment);

    if (!oldMap || !newMap) {
      panel.replaceChildren(fragment);
      return;
    }

    const nodes = Array.from(fragment.childNodes);
    const at = nodes.indexOf(newMap);
    Array.from(panel.childNodes).forEach((child) => child !== oldMap && child.remove());
    oldMap.before(...nodes.slice(0, at));
    oldMap.after(...nodes.slice(at + 1));
    oldMap.setAttribute("data-defo-map", newMap.getAttribute("data-defo-map") ?? "");
  };

  const clear = () => {
    controller?.abort();
    latest += 1;
    shown = "";
    panel.replaceChildren();
  };

  const lookUp = () => {
    window.clearTimeout(timer);

    if (!hasPin() && place.value.trim().length < MIN_LENGTH) {
      clear();
      return;
    }

    const query = new URLSearchParams({
      cafe_name: name.value,
      cafe_place: place.value,
      cafe_lat: lat.value,
      cafe_lng: lng.value,
    }).toString();
    if (query === shown) return;

    controller?.abort();
    controller = new AbortController();
    const request = ++latest;

    fetch(`${url}?${query}`, { headers: { Accept: "text/html" }, signal: controller.signal })
      .then((response) => {
        // A 401 means the sign-in has expired. The post will ask the person to sign in again.
        if (response.status === 401) return null;
        return response.text().then((html) => ({ ok: response.ok, html }));
      })
      .then((result) => {
        if (!result || request !== latest) return;
        show(result.html);
        // Look up the same query again after an error, such as an unavailable geocoder.
        shown = result.ok ? query : "";
      })
      .catch(() => {
        // An aborted or failed request leaves the panel as it is.
      });
  };

  const lookUpAfterPause = () => {
    window.clearTimeout(timer);
    timer = window.setTimeout(lookUp, PAUSE_MS);
  };

  // The pin belongs to the place it was put in, so a new place starts again without one.
  const onPlaceInput = () => {
    setPin(null);
    lookUpAfterPause();
  };

  const onMove = (event: Event) => {
    setPin((event as CustomEvent<MoveDetail>).detail);
    lookUp();
  };

  const cafeInputs = [name, place, lat, lng];

  // The form's reckon, as one of its radio buttons. "" is "Neither".
  const reckonRadio = (value: string) =>
    Array.from(form.querySelectorAll<HTMLInputElement>("input[type=radio][name=reckon]")).find(
      (radio) => radio.value === value,
    );

  // True while the form shows the person's reckon on the chosen cafe, and they did not choose it.
  let showsCafeReckon = false;

  // Locks the form to a listed cafe. The entry fields, and what the person typed in them, stay.
  //
  // A post to a listed cafe saves the form's reckon, and an empty reckon removes the reckon that the
  // person has on the cafe. So when the person has not chosen a reckon, the form shows the one they
  // have on this cafe.
  const choose = (cafe: { name: string; address: string; entryPath: string; reckon: string }) => {
    window.clearTimeout(timer);
    clear();
    cafeInputs.forEach((input) => (input.disabled = true));
    fields.hidden = true;

    chosenName.textContent = cafe.name;
    chosenAddress.textContent = cafe.address;
    chosen.hidden = false;
    form.setAttribute("action", cafe.entryPath);

    const cafeReckon = reckonRadio(cafe.reckon);
    if (cafe.reckon && cafeReckon && reckonRadio("")?.checked) {
      cafeReckon.checked = true;
      showsCafeReckon = true;
    }

    // A screen reader reads the line when it takes the focus.
    chosenLine.focus();
  };

  // Unlocks the form. The cafe fields come back with the values they had, and so does the panel.
  const change = () => {
    form.setAttribute("action", newCafeAction);
    const noReckon = reckonRadio("");
    if (showsCafeReckon && noReckon) noReckon.checked = true;
    showsCafeReckon = false;
    chosen.hidden = true;
    cafeInputs.forEach((input) => (input.disabled = false));
    fields.hidden = false;
    name.focus();
    lookUp();
  };

  // After the person chooses a reckon, it is theirs, and "Change cafe" keeps it.
  const onFormChange = (event: Event) => {
    if ((event.target as HTMLInputElement).name === "reckon") showsCafeReckon = false;
  };

  const onPanelClick = (event: MouseEvent) => {
    const control = (event.target as Element).closest<HTMLElement>("[data-location-choose]");
    const { cafeName, cafeAddress, entryPath, reckon } = control?.dataset ?? {};
    if (!cafeName || !entryPath) return;

    choose({ name: cafeName, address: cafeAddress ?? "", entryPath, reckon: reckon ?? "" });
  };

  name.addEventListener("input", lookUpAfterPause);
  place.addEventListener("input", onPlaceInput);
  name.addEventListener("blur", lookUp);
  place.addEventListener("blur", lookUp);
  panel.addEventListener(MOVE_EVENT, onMove);
  panel.addEventListener("click", onPanelClick);
  form.addEventListener("change", onFormChange);
  changeButton.addEventListener("click", change);

  // The "My location" button beside the place field, and its status message.
  const button = node.querySelector<HTMLButtonElement>("[data-location-use]");
  const status = node.querySelector<HTMLElement>("[data-location-use-status]");
  const onUseLocation = () => {
    if (!button || !status) return;

    button.disabled = true;
    status.textContent = "Finding your location…";

    findPosition(
      (coords) => {
        button.disabled = false;
        status.textContent = "";
        setPin({ lat: coords.latitude, lng: coords.longitude });
        lookUp();
      },
      (message) => {
        button.disabled = false;
        status.textContent = message;
      },
    );
  };

  if (button && status && canFindPosition()) {
    button.addEventListener("click", onUseLocation);
    button.hidden = false;
  }

  // After a failed post, the form comes back with the person's input, and maybe a pin.
  lookUp();

  return {
    destroy: () => {
      window.clearTimeout(timer);
      controller?.abort();
      name.removeEventListener("input", lookUpAfterPause);
      place.removeEventListener("input", onPlaceInput);
      name.removeEventListener("blur", lookUp);
      place.removeEventListener("blur", lookUp);
      panel.removeEventListener(MOVE_EVENT, onMove);
      panel.removeEventListener("click", onPanelClick);
      form.removeEventListener("change", onFormChange);
      changeButton.removeEventListener("click", change);
      button?.removeEventListener("click", onUseLocation);
    },
  };
};
