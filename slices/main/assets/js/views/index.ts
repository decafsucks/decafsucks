import type { Views } from "@icelab/defo";

import { cafeLocationViewFn } from "./cafe-location";
import { mapViewFn } from "./map";
import { useLocationViewFn } from "./use-location";
import { visitDateViewFn } from "./visit-date";

export const views: Views = {
  cafeLocation: cafeLocationViewFn,
  map: mapViewFn,
  useLocation: useLocationViewFn,
  visitDate: visitDateViewFn,
};
