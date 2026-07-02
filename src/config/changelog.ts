export type ChangelogEntry = {
  version: string;
  changes: {
    en: string[];
    de: string[];
  };
};

export const APP_CHANGELOG = [
  {
    version: "3.0.2",
    changes: {
      en: [
        "Added push notifications for important updates.",
        "New customizable Home screen with widgets for Bus, Mensa, News, Untis, and Quick Links.",
        "Various improvements including better timetable integration, PDF handling, and smoother loading.",
      ],
      de: [
        "Push-Benachrichtigungen für wichtige Updates hinzugefügt.",
        "Neuer anpassbarer Startbildschirm mit Widgets für Bus, Mensa, News, Untis und Quick Links.",
        "Zahlreiche Verbesserungen wie optimierte Stundenplan-Integration, PDF-Darstellung und flüssigere Ladezeiten.",
      ],
    },
  },
  {
    version: "3.0.1",
    changes: {
      en: [
        "Added a 'What's New' modal to display recent changes.",
        "Restored the 'UR Walking' feature.",
        "Mensa: Added opening hours and more cafeterias, including the evening cafeteria (Abendmensa).",
        "WebUntis: Added the ability to create personalized calendars and custom subjects.",
        "News: Improved cookie consent management and added a prompt for first-time use.",
      ],
      de: [
        "'Neuerungen'-Ansicht hinzugefügt, um Änderungen beim Update anzuzeigen.",
        "'UR Walking'-Feature ist wieder verfügbar.",
        "Mensa: Öffnungszeiten und weitere Ausgabestellen (inklusive Abendmensa) hinzugefügt.",
        "WebUntis: Es können nun personalisierte Stundenpläne sowie eigene Fächer erstellt werden.",
        "News: Verbessertes Cookie-Einwilligungs-Management inklusive Abfrage beim ersten Start.",
      ],
    },
  },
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
] as const satisfies ChangelogEntry[];
