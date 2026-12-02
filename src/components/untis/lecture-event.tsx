import { FontSize, FontWeight } from "@/constants/design";
import { StyleSheet, Text, View } from "react-native";

const SHORT_SLOT_MINUTES = 45;
// From this length there is space for a lecturer line below the room
const LONG_SLOT_MINUTES = 90;

type EventEndpoint = {
  dateTime?: string;
  date?: string;
};

type LectureEventProps = {
  title?: string;
  location?: string;
  lecturers?: string;
  color?: string;
  start: EventEndpoint;
  end: EventEndpoint;
};

function durationMinutes(start: EventEndpoint, end: EventEndpoint): number {
  const startMs = Date.parse(start.dateTime ?? start.date ?? "");
  const endMs = Date.parse(end.dateTime ?? end.date ?? "");
  if (Number.isNaN(startMs) || Number.isNaN(endMs)) {
    return SHORT_SLOT_MINUTES;
  }
  return (endMs - startMs) / 60000;
}

// Lecture body. The calendar rounds the cell; this fills it with the subject color.
export function LectureEvent({
  title,
  location,
  lecturers,
  color,
  start,
  end,
}: LectureEventProps) {
  const duration = durationMinutes(start, end);
  const showRoom = !!location && duration >= SHORT_SLOT_MINUTES;
  const showLecturers = !!lecturers && duration >= LONG_SLOT_MINUTES;

  return (
    <View style={[styles.fill, { backgroundColor: color || "#1565C0" }]}>
      <Text numberOfLines={showRoom ? 2 : 1} style={styles.title}>
        {title}
      </Text>
      {showRoom ? (
        <Text numberOfLines={1} style={styles.room}>
          {location}
        </Text>
      ) : null}
      {showLecturers ? (
        <Text numberOfLines={1} style={styles.lecturers}>
          {lecturers}
        </Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: {
    flex: 1,
    height: "100%",
    padding: 3,
  },
  title: {
    fontSize: FontSize.xs,
    fontWeight: FontWeight.semibold,
    color: "#fff",
  },
  room: {
    fontSize: FontSize.xs,
    color: "#fff",
  },
  lecturers: {
    fontSize: FontSize.xs,
    color: "#fff",
    opacity: 0.85,
  },
});
