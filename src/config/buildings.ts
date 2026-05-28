export type BuildingConfig = typeof BUILDINGS[number];
export type BuildingCode = BuildingConfig["code"];
export type BuildingsMap = {
    [B in BuildingConfig as B["code"]]: B;
};

// Known buildings at OTH Regensburg (labels are i18n keys)
export const BUILDINGS = [
    { code: "", label: "buildings.ALL", codes: [] },
    { code: "ABC", label: "buildings.ABC", codes: ["A", "B", "C"] },
    { code: "DE", label: "buildings.DE", codes: ["D", "E"] },
    { code: "GHIJ", label: "buildings.GHIJ", codes: ["G", "H", "I", "J"] },
    { code: "K", label: "buildings.K", codes: ["K"] },
    { code: "L", label: "buildings.L", codes: ["L"] },
    { code: "P", label: "buildings.P", codes: ["P"] },
    { code: "STRQ", label: "buildings.STRQ", codes: ["S", "T", "R", "Q"] },
    { code: "U", label: "buildings.U", codes: ["U"] },
    { code: "W", label: "buildings.W", codes: ["W"] },
    { code: "Y", label: "buildings.Y", codes: ["Y"] },
    { code: "BL", label: "buildings.BL", codes: ["BL"] },
    { code: "TB", label: "buildings.TB", codes: ["TB"] },
] as const;

export const BUILDINGS_MAP = Object.fromEntries(
    BUILDINGS.map((b) => [b.code, b])
) as Readonly<BuildingsMap>;