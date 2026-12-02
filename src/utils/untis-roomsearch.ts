import { useUntisContext } from "@/contexts/untis-client-context";
import { useMemo, useState } from "react";
import { type BuildingCode, BUILDINGS_MAP } from "@/config/buildings";
import {
  type QueryClient,
  usePrefetchQuery,
  useQuery,
  useQueryClient,
} from "@tanstack/react-query";
import {
  type UntisLesson,
  type WebUntisClient,
  type UntisElement,
  UntisElementType,
} from "@/services/webuntis-client";
import {
  formatDateToUntis,
  getMonday,
  parseUntisDateTime,
} from "@/utils/untis-helpers";
import { Platform } from "react-native";

export type UseFreeRoomsOptions = {
  enabled: boolean;
};

export type UseFreeRoomsResult = {
  data: UntisElement[];
  isLoading: boolean;
  isFetching: boolean;
  error: Error | null;
  update: (
    date: number,
    startTime: number,
    endTime: number,
    selectedBuilding: BuildingCode,
  ) => void;
  retry: () => Promise<void>;
};

type RoomOccupancy = { startTime: number; endTime: number }[];

const ROOM_TIMETABLE_STALE_TIME = 10 * 60 * 1000;

function applyBuildingFilter(
  rooms: UntisElement[],
  selectedBuilding: BuildingCode,
) {
  if (!selectedBuilding) {
    return rooms;
  }
  const { codes } = BUILDINGS_MAP[selectedBuilding];
  return rooms.filter(({ name }) => {
    const capitalizedName = name.toUpperCase();
    return codes.some((code) => capitalizedName.startsWith(code));
  });
}

function isPublicRoom({ longName }: UntisElement): boolean {
  return (
    longName.indexOf("Hörsaal -") !== -1 ||
    longName.indexOf("CIP-Pool -") !== -1
  );
}

// Monday and Sunday (YYYYMMDD) of the week containing `date`
function getWeekBounds(date: number) {
  const monday = getMonday(parseUntisDateTime(date, 0));
  const sunday = new Date(monday);
  sunday.setDate(monday.getDate() + 6);
  return {
    monday: formatDateToUntis(monday),
    sunday: formatDateToUntis(sunday),
  };
}

// Fetches the timetable of every room for the week containing `date`.
// Each room week is cached on its own, so other days of the same week and
// other building filters reuse it.
async function fetchRoomOccupancy(
  client: WebUntisClient,
  queryClient: QueryClient,
  rooms: readonly UntisElement[],
  date: number,
  batchSize: number,
): Promise<Map<number, RoomOccupancy>> {
  const { monday, sunday } = getWeekBounds(date);
  const occupancy = new Map<number, RoomOccupancy>();

  for (let i = 0; i < rooms.length; i += batchSize) {
    const batch = rooms.slice(i, i + batchSize);
    const results = await Promise.all(
      batch.map(({ id }) =>
        queryClient.fetchQuery({
          queryKey: ["roomTimetable", id, monday],
          queryFn: () =>
            client.getTimetable(id, monday, sunday, UntisElementType.Room),
          staleTime: ROOM_TIMETABLE_STALE_TIME,
        }),
      ),
    );

    batch.forEach(({ id }, index) => {
      const lessons: UntisLesson[] = results[index] ?? [];
      occupancy.set(
        id,
        lessons
          .filter(
            (lesson) => lesson.date === date && lesson.type !== "CANCELLED",
          )
          .map(({ startTime, endTime }) => ({ startTime, endTime })),
      );
    });
  }

  return occupancy;
}

export function useFreeRooms(
  date: number,
  startTime: number,
  endTime: number,
  selectedBuilding: BuildingCode,
  { enabled }: UseFreeRoomsOptions,
): UseFreeRoomsResult {
  const [appliedRoomSearchDate, setAppliedRoomSearchDate] = useState(date);
  const [appliedRoomStartTime, setAppliedRoomStartTime] = useState(startTime);
  const [appliedRoomEndTime, setAppliedRoomEndTime] = useState(endTime);
  const [appliedSelectedBuilding, setAppliedSelectedBuilding] =
    useState(selectedBuilding);

  function update(
    date: number,
    startTime: number,
    endTime: number,
    selectedBuilding: BuildingCode,
  ) {
    setAppliedRoomSearchDate(date);
    setAppliedRoomStartTime(startTime);
    setAppliedRoomEndTime(endTime);
    setAppliedSelectedBuilding(selectedBuilding);
  }

  const { client } = useUntisContext();
  const queryClient = useQueryClient();

  const roomsQueryOption = {
    queryKey: ["rooms"],
    queryFn: () => client.getRooms(),
    staleTime: 30_000 * 60,
    enabled,
    refetchOnWindowFocus: false,
  };

  usePrefetchQuery(roomsQueryOption);

  const roomsQuery = useQuery(roomsQueryOption);

  const candidateRooms = useMemo(
    () =>
      applyBuildingFilter(
        roomsQuery.data ?? [],
        appliedSelectedBuilding,
      ).filter(isPublicRoom),
    [roomsQuery.data, appliedSelectedBuilding],
  );

  const occupiedRoomsQuery = useQuery({
    queryKey: [
      "roomOccupancy",
      appliedRoomSearchDate,
      candidateRooms.map(({ id }) => id),
    ],
    queryFn: () =>
      fetchRoomOccupancy(
        client,
        queryClient,
        candidateRooms,
        appliedRoomSearchDate,
        Platform.OS === "ios" ? 5 : 15,
      ),
    enabled: enabled && roomsQuery.isSuccess,
    staleTime: ROOM_TIMETABLE_STALE_TIME,
    // Map is not JSON-serializable, keep it out of the persisted cache
    gcTime: 0,
    refetchOnWindowFocus: false,
  });

  const isLoading = roomsQuery.isLoading || occupiedRoomsQuery.isLoading;
  const isFetching = roomsQuery.isFetching || occupiedRoomsQuery.isFetching;
  const error = roomsQuery.error ?? occupiedRoomsQuery.error;

  async function retry() {
    await Promise.all([roomsQuery.refetch(), occupiedRoomsQuery.refetch()]);
  }

  const freeRooms = useMemo(() => {
    const occupiedRooms = occupiedRoomsQuery.data;
    if (!occupiedRooms) {
      return [];
    }
    return candidateRooms.filter(({ id }) => {
      const occupiedSlots = occupiedRooms.get(id) ?? [];
      const hasConflict = occupiedSlots.some(
        ({ startTime, endTime }) =>
          !(endTime <= appliedRoomStartTime || startTime >= appliedRoomEndTime),
      );
      return !hasConflict;
    });
  }, [
    occupiedRoomsQuery.data,
    candidateRooms,
    appliedRoomStartTime,
    appliedRoomEndTime,
  ]);

  return {
    data: freeRooms,
    isLoading,
    isFetching,
    error,
    update,
    retry,
  };
}
