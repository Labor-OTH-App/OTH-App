import i18n from "@/i18n";

// Mensa menu URLs
export const MENSA = {
  SEYBOTH:
    "https://stwno.de/infomax/daten-extern/html/speiseplaene.php?einrichtung=HS-R-tag",
  SEYBOTH_EVENING:
    "https://stwno.de/infomax/daten-extern/html/speiseplaene.php?einrichtung=HS-R-abend",
  PRUEFENING:
    "https://stwno.de/infomax/daten-extern/html/speiseplaene.php?einrichtung=Cafeteria-Pruefening",
  MASCHINENBAU:
    "https://stwno.de/infomax/daten-extern/html/speiseplaene.php?einrichtung=HS-R-Cafeteria-Maschinenbau",
} as const;

export const MENSA_INFO_DE = {
  SEYBOTH_MENSA: "https://stwno.de/de/gastronomie/mensen/mensa-oth-regensburg",
  ARCHITEKTUR:
    "https://stwno.de/de/gastronomie/cafeterien-regensburg/cafeteria-architektur-oth",
  MASCHINENBAU:
    "https://stwno.de/de/gastronomie/cafeterien-regensburg/cafeteria-maschinenbau-oth",
  PRUEFENING:
    "https://stwno.de/de/gastronomie/cafeterien-regensburg/cafeteria-pruefening-oth",
  SEYBOTH_CAFETE:
    "https://stwno.de/de/gastronomie/cafeterien-regensburg/cafeteria-seybothstrasse-oth",
} as const;

export const MENSA_INFO_EN = {
  SEYBOTH_MENSA:
    "https://stwno.de/en/gastro-en/mensa-en/mensa-hs-regensburg-en",
  ARCHITEKTUR:
    "https://stwno.de/en/gastro-en/cafeterias-regensburg/cafeteria-architektur-oth",
  MASCHINENBAU:
    "https://stwno.de/en/gastro-en/cafeterias-regensburg/cafeteria-maschinenbau-oth",
  PRUEFENING:
    "https://stwno.de/en/gastro-en/cafeterias-regensburg/cafeteria-pruefening-oth",
  SEYBOTH_CAFETE:
    "https://stwno.de/en/gastro-en/cafeterias-regensburg/cafeteria-seybothstrasse-oth",
} as const;

type MensaKey = keyof typeof MENSA_INFO_DE;

export const getMensaInfoUrl = (key: MensaKey) => {
  return i18n.language === "de" ? MENSA_INFO_DE[key] : MENSA_INFO_EN[key];
};
