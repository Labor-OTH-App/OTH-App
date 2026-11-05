/**
 * Demo mode logic and data for WebUntis.
 * Used for app review (App Store/Google Play) and testing without real credentials.
 */

export const DEMO_SESSION_ID = "demo-session-id";
export const DEMO_USERNAME = "reviewer";
export const DEMO_PASSWORD = "reviewer";

/**
 * Checks if the provided credentials match the demo account.
 */
export function isDemoLogin(user: string, pass: string): boolean {
  return user.toLowerCase() === DEMO_USERNAME && pass === DEMO_PASSWORD;
}

export type DemoRpcResponse = { result: unknown[] };

/**
 * Handles RPC calls in demo mode by returning mock data.
 */
export function handleDemoRpc(
  method: string,
  params: Record<string, unknown>,
): DemoRpcResponse {
  // We don't use log here to avoid dependency on webuntis-client's internal logger
  // The caller can log if needed.

  if (method === "getKlassen" || method === "getClasses") {
    return {
      result: [
        { id: 1, name: "DEMO-1", longName: "Demo Class 1" },
        { id: 2, name: "DEMO-2", longName: "Demo Class 2" },
      ],
    };
  }

  if (method === "getRooms" || method === "getLocations") {
    return {
      result: [
        { id: 101, name: "D101", longName: "Demo Room 101" },
        { id: 102, name: "D102", longName: "Demo Room 102" },
      ],
    };
  }

  if (method === "getTimetable") {
    const options = params.options;
    const optionsStartDate =
      typeof options === "object" && options !== null && "startDate" in options
        ? options.startDate
        : undefined;
    const date = (params.startDate as number) || optionsStartDate || 20260101;
    return {
      result: [
        {
          id: 1,
          date: date,
          startTime: 800,
          endTime: 930,
          kl: [{ id: 1, name: "DEMO-1" }],
          su: [{ id: 10, name: "Math", longname: "Mathematics" }],
          ro: [{ id: 101, name: "D101" }],
          te: [{ id: 201, name: "Dem" }],
        },
        {
          id: 2,
          date: date,
          startTime: 1000,
          endTime: 1130,
          kl: [{ id: 1, name: "DEMO-1" }],
          su: [{ id: 11, name: "Phys", longname: "Physics" }],
          ro: [{ id: 102, name: "D102" }],
          te: [
            { id: 202, name: "Lab" },
            { id: 203, name: "Tes" },
          ],
        },
      ],
    };
  }

  return { result: [] };
}
