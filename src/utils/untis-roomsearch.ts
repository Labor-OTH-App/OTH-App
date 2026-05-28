import { useUntisContext } from "@/contexts/untis-client-context";
import { useMemo, useState } from "react";
import { type BuildingCode, BUILDINGS_MAP } from "@/config/buildings";
import { usePrefetchQuery, useQuery } from "@tanstack/react-query";
import type {
  UntisLesson,
  WebUntisClient,
  UntisElement,
} from "@/services/webuntis-client";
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

function selectOccupiedRooms(
  lessons: readonly UntisLesson[],
): ReadonlyMap<number, RoomOccupancy> {
  const map = new Map<number, RoomOccupancy>();
  const seen = new Set<number>();
  for (const { id, ro: room, startTime, endTime } of lessons) {
    if (seen.has(id)) {
      continue;
    }
    seen.add(id);
    for (const { id: roomId } of room) {
      if (!roomId) {
        continue;
      }
      const occupiedSlots = map.get(roomId);
      const slot = { startTime, endTime };
      if (occupiedSlots) {
        occupiedSlots.push(slot);
      } else {
        map.set(roomId, [slot]);
      }
    }
  }
  return map;
}

async function fetchTimetables(
  client: WebUntisClient,
  classes: readonly UntisElement[],
  date: number,
  batchSize = 1,
) {
  const results: UntisLesson[] = [];
  if (classes.length === 0) {
    return results;
  }

  if (batchSize <= 1) {
    for (const { id } of classes) {
      const res = await client.getTimetable(id, date, date);
      results.push(...res);
    }
    return results;
  }

  for (let i = 0; i < classes.length; i += batchSize) {
    const batch = classes.slice(i, i + batchSize);
    const promises = batch.map(({ id }) => client.getTimetable(id, date, date));
    const batchResults = await Promise.all(promises);
    for (const res of batchResults) {
      results.push(...res);
    }
  }

  return results;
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

  const roomsQueryOption = {
    queryKey: ["rooms"],
    queryFn: () => client.getRooms(),
    staleTime: 30_000 * 60,
    enabled,
    refetchOnWindowFocus: false,
  };

  const classesQueryOption = {
    queryKey: ["classes"],
    queryFn: () => client.getClasses(),
    staleTime: 30_000 * 60,
    enabled,
    refetchOnWindowFocus: false,
  };

  usePrefetchQuery(roomsQueryOption);
  usePrefetchQuery(classesQueryOption);

  const roomsQuery = useQuery(roomsQueryOption);
  const classesQuery = useQuery(classesQueryOption);

  const classes = classesQuery.data ?? [];

  const occupiedRoomsQuery = useQuery({
    queryKey: ["timetables", appliedRoomSearchDate],
    queryFn: () =>
      fetchTimetables(
        client,
        classes,
        appliedRoomSearchDate,
        Platform.OS === "ios" ? 5 : 15,
      ),
    select: selectOccupiedRooms,
    enabled,
    staleTime: 10_000 * 60,
    refetchOnWindowFocus: false,
  });

  const isLoading =
    roomsQuery.isLoading ||
    classesQuery.isLoading ||
    occupiedRoomsQuery.isLoading;
  const isFetching =
    roomsQuery.isFetching ||
    classesQuery.isFetching ||
    occupiedRoomsQuery.isFetching;
  const error =
    roomsQuery.error ?? classesQuery.error ?? occupiedRoomsQuery.error;

  async function retry() {
    await Promise.all([
      roomsQuery.refetch(),
      classesQuery.refetch(),
      occupiedRoomsQuery.refetch(),
    ]);
  }

  const freeRooms = useMemo(() => {
    const occupiedRooms =
      occupiedRoomsQuery.data ?? new Map<number, RoomOccupancy>();
    const allRooms = roomsQuery.data ?? [];
    const rooms = allRooms.filter(({ id }) => {
      const occupiedSlots = occupiedRooms.get(id) ?? [];
      const hasConflict = occupiedSlots.some(
        ({ startTime, endTime }) =>
          !(endTime <= appliedRoomStartTime || startTime >= appliedRoomEndTime),
      );
      return !hasConflict;
    });
    return applyBuildingFilter(rooms, appliedSelectedBuilding).filter(
      isPublicRoom,
    );
  }, [
    occupiedRoomsQuery.data,
    roomsQuery.data,
    appliedSelectedBuilding,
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
