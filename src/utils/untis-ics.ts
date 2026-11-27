import type { CalendarEvent } from "@/components/untis/timetable-view";
import { createEventsAsync } from "ics";
import type { EventAttributes, HeaderAttributes } from "ics";
import { Paths, File, EncodingType } from "expo-file-system";
import * as Sharing from "expo-sharing";
import * as IntentLauncher from "expo-intent-launcher";
import { Platform } from "react-native";

export type ICSExport = {
  value: string;
};

export type ICSExportArgs = {
  events: CalendarEvent[];
  header?: Partial<HeaderAttributes>;
};

export async function writeICSFileFromEvents(
  calendarName: string,
  eventArgs: ICSExportArgs,
): Promise<void> {
  const { value } = await createICSFromEvents(eventArgs);

  const safeFileName = calendarName.replace(/[^a-zA-Z0-9]/g, "_") + ".ics";
  const file = new File(Paths.document, safeFileName);

  try {
    file.create({ overwrite: true });
    await file.write(value, { encoding: EncodingType.UTF8 });
    if (Platform.OS === "android") {
      await IntentLauncher.startActivityAsync("android.intent.action.VIEW", {
        data: file.contentUri,
        flags: 1,
        type: "text/calendar",
      });
    } else {
      await Sharing.shareAsync(file.uri, {
        mimeType: "text/calendar",
        UTI: "com.apple.icalendar",
      });
    }
  } catch (error) {
    console.error("Error writing ICS file:", error);
  }
}

export async function createICSFromEvents({
  events,
  header,
}: ICSExportArgs): Promise<ICSExport> {
  const eventAttributes = events.map(mapCalendarEventToEventAttributes);
  const { error, value } = await createEventsAsync(eventAttributes, header);
  if (error || !value) {
    throw new Error(`Error creating ICS file: ${error}`);
  }
  return { value };
}

function parseDateToArray(
  isoString: string,
): [number, number, number, number, number] {
  const date = new Date(isoString);
  return [
    date.getFullYear(),
    date.getMonth() + 1, // ics library requires months to be 1-12
    date.getDate(),
    date.getHours(),
    date.getMinutes(),
  ];
}

function mapCalendarEventToEventAttributes({
  title,
  start,
  end,
  location,
  fullTitle,
}: CalendarEvent): EventAttributes {
  return {
    start: parseDateToArray(start.dateTime),
    end: parseDateToArray(end.dateTime),
    title,
    description: fullTitle,
    location: location,
  };
}
