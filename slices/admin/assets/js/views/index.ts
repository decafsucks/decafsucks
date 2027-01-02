import type { Views } from "@icelab/defo";
import { accountMenuViewFn } from "@app/js/views/account-menu";
import { mapViewFn } from "@app/js/views/map";

export const views: Views = {
  accountMenu: accountMenuViewFn,
  map: mapViewFn,
};
