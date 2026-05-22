export type ChangelogEntry = {
  version: string;
  changes: {
    en: string[];
    de: string[];
  };
};

export const APP_CHANGELOG: ChangelogEntry[] = [
  {
    version: "3.0.0",
    changes: {
      en: [
        "Complete app rebuild.",
        "New Mensa, RVV, and WebUntis integrations.",
      ],
      de: [
        "Komplette Neuentwicklung der App.",
        "Neue Mensa-, RVV- und WebUntis-Integrationen.",
      ],
    },
  },
];
