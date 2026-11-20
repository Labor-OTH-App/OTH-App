import type { MENSA_INFO_DE } from "@/config/mensa";
import { MENSA } from "@/config/mensa";

type InfoKey = keyof typeof MENSA_INFO_DE;

export type LocationKey =
  | "seyboth"
  | "seyboth_evening"
  | "cafeteria_pruefening"
  | "cafeteria_maschinenbau"
  | "cafeteria_seyboth"
  | "cafeteria_architektur";

export type DropdownItem = {
  key: LocationKey;
  label: string;
  infoUrl: InfoKey;
  url?: string;
  /** i18n key shown instead of the menu when there is no `url` */
  noMenuText?: string;
};

type DropdownSection = {
  label: string;
  items: DropdownItem[];
};

export const DEFAULT_LOCATION: LocationKey = "seyboth";

export const LOCATIONS = [
  {
    label: "mensa.groups.mensa",
    items: [
      {
        key: "seyboth",
        label: "mensa.locations.seyboth",
        url: MENSA.SEYBOTH,
        infoUrl: "SEYBOTH_MENSA",
      },
      {
        key: "seyboth_evening",
        label: "mensa.locations.seyboth_evening",
        url: MENSA.SEYBOTH_EVENING,
        infoUrl: "SEYBOTH_MENSA",
      },
    ],
  },
  {
    label: "mensa.groups.cafeteria",
    items: [
      {
        key: "cafeteria_pruefening",
        label: "mensa.locations.cafeteria_pruefening",
        url: MENSA.PRUEFENING,
        infoUrl: "PRUEFENING",
      },
      {
        key: "cafeteria_maschinenbau",
        label: "mensa.locations.cafeteria_maschinenbau",
        url: MENSA.MASCHINENBAU,
        infoUrl: "MASCHINENBAU",
      },
      {
        key: "cafeteria_seyboth",
        label: "mensa.locations.cafeteria_seyboth",
        infoUrl: "SEYBOTH_CAFETE",
        noMenuText: "mensa.no_menu",
      },
      {
        key: "cafeteria_architektur",
        label: "mensa.locations.cafeteria_architektur",
        infoUrl: "ARCHITEKTUR",
        noMenuText: "mensa.architektur_menu",
      },
    ],
  },
] as const satisfies DropdownSection[];

export const ITEMS_BY_KEY = LOCATIONS.reduce<Record<LocationKey, DropdownItem>>(
  (acc, section) => {
    for (const item of section.items) {
      acc[item.key] = item;
    }
    return acc;
  },
  {} as Record<LocationKey, DropdownItem>,
);

export const isLocationKey = (value: unknown): value is LocationKey =>
  typeof value === "string" && value in ITEMS_BY_KEY;
