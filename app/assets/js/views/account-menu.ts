import type { ViewFn } from "@icelab/defo";

// Wait this long after the mouse leaves before the menu closes. The wait lets the mouse cross the
// gap between "Account" and the panel.
const CLOSE_DELAY_MS = 200;

// The account menu at the end of the site nav. The node is its `details` element.
//
// Without JavaScript, or with a touch screen, the menu opens and closes with a click or a tap, as
// any `details` element does. This view adds three things:
//
// - The menu opens while a mouse is over it. A mouse click on "Account" then does nothing, so that
//   it does not close the menu that the mouse has just opened.
// - Escape closes the menu, and puts the focus back on "Account".
// - A click outside the menu closes it.
export const accountMenuViewFn: ViewFn<Record<string, never>> = (node: HTMLElement) => {
  if (!(node instanceof HTMLDetailsElement)) return;

  const menu = node;
  const summary = menu.querySelector("summary");
  let closeTimer: number | undefined;

  const cancelClose = () => {
    window.clearTimeout(closeTimer);
    closeTimer = undefined;
  };

  const onPointerEnter = (event: PointerEvent) => {
    if (event.pointerType !== "mouse") return;
    cancelClose();
    menu.open = true;
  };

  const onPointerLeave = (event: PointerEvent) => {
    if (event.pointerType !== "mouse") return;
    cancelClose();
    closeTimer = window.setTimeout(() => (menu.open = false), CLOSE_DELAY_MS);
  };

  const onSummaryClick = (event: MouseEvent) => {
    if (event instanceof PointerEvent && event.pointerType === "mouse") event.preventDefault();
  };

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key !== "Escape" || !menu.open) return;
    menu.open = false;
    summary?.focus();
  };

  const onDocumentClick = (event: MouseEvent) => {
    if (menu.open && !menu.contains(event.target as Node)) menu.open = false;
  };

  menu.addEventListener("pointerenter", onPointerEnter);
  menu.addEventListener("pointerleave", onPointerLeave);
  summary?.addEventListener("click", onSummaryClick);
  menu.addEventListener("keydown", onKeyDown);
  document.addEventListener("click", onDocumentClick);

  return {
    destroy: () => {
      cancelClose();
      menu.removeEventListener("pointerenter", onPointerEnter);
      menu.removeEventListener("pointerleave", onPointerLeave);
      summary?.removeEventListener("click", onSummaryClick);
      menu.removeEventListener("keydown", onKeyDown);
      document.removeEventListener("click", onDocumentClick);
    },
  };
};
