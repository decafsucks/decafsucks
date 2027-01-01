import type { ViewFn } from "@icelab/defo";

const ERROR_MESSAGES: Record<number, string> = {
  1: "You did not allow this site to use your location. You can type a place instead.",
  2: "Your location is not available right now. You can type a place instead.",
  3: "Finding your location took too long. Please try again, or type a place.",
};

// True when the browser can give a location.
export const canFindPosition = (): boolean => "geolocation" in navigator;

// Asks the browser for the person's location. On a failure, it gives a message to show them.
export const findPosition = (
  onFound: (coords: GeolocationCoordinates) => void,
  onFailed: (message: string) => void,
) => {
  navigator.geolocation.getCurrentPosition(
    ({ coords }) => onFound(coords),
    (error) => onFailed(ERROR_MESSAGES[error.code] ?? "We could not find your location. You can type a place instead."),
    { timeout: 10_000, maximumAge: 60_000 },
  );
};

// Five decimal places is about one metre, which is close enough to find cafes.
const round = (degrees: number): string => degrees.toFixed(5);

// A "use my location" button inside a form. It finds the browser's location, puts it in the
// control's `lat` and `lng` inputs, and submits the form.
//
// The inputs start disabled, so the form does not send them without a location. The control starts
// hidden, and this view shows it only when the browser can give a location, so people without
// JavaScript or geolocation see only the rest of the form.
export const useLocationViewFn: ViewFn<Record<string, never>> = (node: HTMLElement) => {
  const form = node.closest("form");
  const button = node.querySelector("button");
  const status = node.querySelector("[role=status]");
  const lat = node.querySelector<HTMLInputElement>("input[name=lat]");
  const lng = node.querySelector<HTMLInputElement>("input[name=lng]");
  if (!form || !button || !status || !lat || !lng || !canFindPosition()) return;

  const onClick = () => {
    // Check the rest of the form first, such as any required field, before asking for the location.
    if (!form.reportValidity()) return;

    button.disabled = true;
    status.textContent = "Finding your location…";

    findPosition(
      (coords) => {
        lat.value = round(coords.latitude);
        lng.value = round(coords.longitude);
        lat.disabled = false;
        lng.disabled = false;
        form.submit();
      },
      (message) => {
        button.disabled = false;
        status.textContent = message;
      },
    );
  };

  button.addEventListener("click", onClick);
  node.hidden = false;

  return {
    destroy: () => {
      button.removeEventListener("click", onClick);
    },
  };
};
