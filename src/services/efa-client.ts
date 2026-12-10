// Shared client for the EFA (Elektronische Fahrplanauskunft) API at RVV
// Usage: efaRequest('XML_DM_REQUEST', { name_dm: ..., type_dm: 'stopID', ... })
// outputFormat is always 'JSON'. HTTP errors and EFA error payloads throw.

export const EFA_BASE_URL = "https://efa.rvv.de/efa/";

export async function efaRequest(
  endpoint: string,
  params: Record<string, string>,
): Promise<unknown> {
  const query = new URLSearchParams({ ...params, outputFormat: "JSON" });
  const res = await fetch(`${EFA_BASE_URL}${endpoint}?${query}`, {
    headers: { Accept: "*/*" },
  });
  if (!res.ok) {
    throw new Error(`HTTP ${res.status}`);
  }

  const json = JSON.parse(await res.text()) as {
    error?: unknown;
    errorList?: unknown;
  } | null;
  if (json?.error || json?.errorList) {
    throw new Error(
      `EFA error: ${JSON.stringify(json.error ?? json.errorList)}`,
    );
  }
  return json;
}
