export type ChangelogEntry = {
  version: Semver;
  changes: {
    en: string[];
    de: string[];
  };
};

export const APP_CHANGELOG = [
  {
    version: "3.0.6",
    changes: {
      en: [
        "WebUntis: No login needed anymore. Timetables and room search work without an account, and saved login data is deleted from your device.",
        "WebUntis: Lecturers are now shown for each lesson.",
        "WebUntis: Free room search is much faster.",
        "WebUntis: Clear message when OTH timetables are not publicly available.",
      ],
      de: [
        "WebUntis: Keine Anmeldung mehr nötig. Stundenpläne und Raumsuche funktionieren ohne Account, gespeicherte Anmeldedaten werden vom Gerät gelöscht.",
        "WebUntis: Die Dozierenden werden jetzt bei jeder Veranstaltung angezeigt.",
        "WebUntis: Die Suche nach freien Räumen ist deutlich schneller.",
        "WebUntis: Klarer Hinweis, wenn die OTH-Stundenpläne nicht öffentlich verfügbar sind.",
      ],
    },
  },
  {
    version: "3.0.5",
    changes: {
      en: ["WebUntis: Improved feedback when entering wrong credentials."],
      de: [
        "WebUntis: Verbessertes Feedback bei der Eingabe falscher Anmeldeinformationen.",
      ],
    },
  },
  {
    version: "3.0.4",
    changes: {
      en: ["The app is now available on the Apple App Store for iOS devices."],
      de: [
        "Die App ist ab sofort im Apple App Store für iOS-Geräte verfügbar.",
      ],
    },
  },
  {
    version: "3.0.3",
    changes: {
      en: [
        "Added GPS support for 'UR Walking' and buses.",
        "Optimized app layout for the Android navigation bar.",
        "WebUntis: Added schedule export in ICS format.",
      ],
      de: [
        "GPS-Unterstützung für 'UR Walking' und Busse hinzugefügt.",
        "Optimierte Darstellung für die Android-Navigationsleiste.",
        "WebUntis: Stundenplan-Export im ICS-Format hinzugefügt.",
      ],
    },
  },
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

export type Semver = `${number}.${number}.${number}`;
