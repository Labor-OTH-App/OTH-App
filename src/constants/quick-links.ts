import type { Href } from "expo-router";

export interface QuickLink {
  id: string;
  labelKey: string;
  url?: string;
  href?: Href;
  icon: string;
}

export const DEFAULT_QUICK_LINKS: QuickLink[] = [
  {
    id: "ql_elearning",
    labelKey: "quicklinks.elearning",
    url: "https://elearning.oth-regensburg.de",
    icon: "desktop-outline",
  },
  {
    id: "ql_hisinone",
    labelKey: "quicklinks.hisinone",
    url: "https://hisinone-studium.oth-regensburg.de",
    icon: "school-outline",
  },
  {
    id: "ql_ptp",
    labelKey: "quicklinks.ptp",
    url: "https://ptp.oth-regensburg.de/ptp/index.xhtml",
    icon: "clipboard-outline",
  },
  {
    id: "ql_email",
    labelKey: "quicklinks.email",
    url: "https://outlook.office.com",
    icon: "mail-outline",
  },
  {
    id: "ql_openinghours",
    labelKey: "quicklinks.openinghours",
    url: "https://www.oth-regensburg.de/die-oth/termine-und-oeffnungszeiten",
    icon: "time-outline",
  },
  {
    id: "ql_semestercalendar",
    labelKey: "quicklinks.semestercalendar",
    url: "https://www.oth-regensburg.de/fileadmin/Bereiche/Organisation/Termine_und_Oeffnungszeiten/WiSe2026_-_Semesterkalender.pdf",
    icon: "calendar-outline",
  },
  {
    id: "ql_navigator",
    labelKey: "quicklinks.navigator",
    href: "/(tabs)/navigator",
    icon: "walk-outline",
  },
  {
    id: "ql_jobboerse",
    labelKey: "quicklinks.jobboard",
    href: "/(tabs)/jobboerse",
    icon: "briefcase-outline",
  },
];
