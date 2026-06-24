// Faculty display labels
export const FACULTY_LABELS: Record<string, string> = {
  ANK: "Natur- & Kulturwissenschaften",
  A: "Architektur",
  B: "Bauingenieurwesen",
  BM: "Betriebswirtschaft",
  EI: "Elektro- & Informationstechnik",
  IM: "Informatik & Mathematik",
  MB: "Maschinenbau",
  SG: "Sozial- & Gesundheitswissenschaften",
};

// Ordered list of faculty keys
export const FACULTIES = [
  "ANK",
  "A",
  "B",
  "BM",
  "EI",
  "IM",
  "MB",
  "SG",
] as const;

// Faculty colors
export const FACULTY_COLORS: Record<string, string> = {
  ANK: "#d5d2c2",
  A: "#ffed00",
  B: "#EF7D00",
  BM: "#C22E0C",
  EI: "#831F82",
  IM: "#164194",
  MB: "#009BAC",
  SG: "#008C49",
};

// Faculty news feed URLs
export const NEWS_FEEDS: Record<string, string> = {
  ANK: "https://natur-kulturwissenschaften.oth-regensburg.de/news",
  A: "https://architektur.oth-regensburg.de/news-1",
  B: "https://bauingenieurwesen.oth-regensburg.de/news",
  BM: "https://betriebswirtschaft.oth-regensburg.de/news",
  EI: "https://elektro-informationstechnik.oth-regensburg.de/news",
  IM: "https://informatik-mathematik.oth-regensburg.de/news",
  MB: "https://maschinenbau.oth-regensburg.de/news",
  SG: "https://sozial-gesundheitswissenschaften.oth-regensburg.de/news",
};
