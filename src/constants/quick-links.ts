export interface QuickLink {
  id: string;
  labelKey: string;
  url: string;
  icon: string;
}

export const DEFAULT_QUICK_LINKS: QuickLink[] = [
  {
    id: 'ql_rooms',
    labelKey: 'quicklinks.rooms',
    url: 'https://www.oth-regensburg.de/studium/semesterablauf-pruefungen/raumplaene.html',
    icon: 'business-outline',
  },
  {
    id: 'ql_library',
    labelKey: 'quicklinks.library',
    url: 'https://www.oth-regensburg.de/einrichtungen/bibliothek.html',
    icon: 'library-outline',
  },
  {
    id: 'ql_exams',
    labelKey: 'quicklinks.exams',
    url: 'https://www.oth-regensburg.de/studium/semesterablauf-pruefungen/pruefungsangelegenheiten.html',
    icon: 'document-text-outline',
  },
  {
    id: 'ql_contacts',
    labelKey: 'quicklinks.contacts',
    url: 'https://www.oth-regensburg.de/hochschule/personen.html',
    icon: 'people-outline',
  },
  {
    id: 'ql_elearning',
    labelKey: 'quicklinks.elearning',
    url: 'https://elearning.oth-regensburg.de',
    icon: 'desktop-outline',
  },
];
