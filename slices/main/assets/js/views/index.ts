import type { Views } from "@icelab/defo";
import { accountMenuViewFn } from "@app/js/views/account-menu";
import { mapViewFn } from "@app/js/views/map";

import { cafeLocationViewFn } from "./cafe-location";
import { useLocationViewFn } from "./use-location";
import { visitDateViewFn } from "./visit-date";

export const views: Views = {
  accountMenu: accountMenuViewFn,
  cafeLocation: cafeLocationViewFn,
  map: mapViewFn,
  useLocation: useLocationViewFn,
  visitDate: visitDateViewFn,
};
