import type { ViewFn } from "@icelab/defo";

// Today's date in the browser's own time zone, as a date input takes it: "2026-12-30".
const today = (): string => {
  const now = new Date();
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`;
};

type Props = {
  // Start an empty input with today's date.
  defaultToday?: boolean;
};

// A date input with a "Today" button and an "Undated" button.
//
// "Today" uses the browser's date, so that it matches the person's own day. "Undated" empties the
// input, which some browsers give no easy way to do. The buttons start hidden, and this view shows
// them.
export const visitDateViewFn: ViewFn<Props> = (node: HTMLElement, props: Props) => {
  const input = node.querySelector<HTMLInputElement>("input[type=date]");
  const todayButton = node.querySelector<HTMLButtonElement>("[data-visit-date-today]");
  const clearButton = node.querySelector<HTMLButtonElement>("[data-visit-date-clear]");
  if (!input || !todayButton || !clearButton) return;

  const update = () => {
    clearButton.disabled = input.value === "";
  };

  const setValue = (value: string) => {
    input.value = value;
    update();
    input.focus();
  };

  const onToday = () => setValue(today());
  const onClear = () => setValue("");

  todayButton.addEventListener("click", onToday);
  clearButton.addEventListener("click", onClear);
  input.addEventListener("input", update);

  if (props.defaultToday && input.value === "") input.value = today();
  update();
  todayButton.hidden = false;
  clearButton.hidden = false;

  return {
    destroy: () => {
      todayButton.removeEventListener("click", onToday);
      clearButton.removeEventListener("click", onClear);
      input.removeEventListener("input", update);
    },
  };
};
