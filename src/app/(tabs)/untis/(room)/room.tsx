import { useState } from "react";
import { StyleSheet, View } from "react-native";
import { useRouter } from "expo-router";
import { RoomSearch } from "@/components/untis/room-search";
import { useAppTheme } from "@/contexts/theme-context";
import { useFreeRooms } from "@/utils/untis-roomsearch";
import { formatDateToUntis, formatTimeToUntis } from "@/utils/untis-helpers";
import type { BuildingCode } from "@/config/buildings";

export default function UntisRoom() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const router = useRouter();

  const [roomSearchDate, setRoomSearchDate] = useState(new Date());
  const [roomStartTime, setRoomStartTime] = useState(() => {
    const d = new Date();
    d.setHours(8, 0, 0, 0);
    return d;
  });
  const [roomEndTime, setRoomEndTime] = useState(() => {
    const d = new Date();
    d.setHours(10, 0, 0, 0);
    return d;
  });
  const [selectedBuilding, setSelectedBuilding] = useState<BuildingCode>("");

  const dateUntis = formatDateToUntis(roomSearchDate);
  const startTimeUntis = formatTimeToUntis(
    roomStartTime.getHours(),
    roomStartTime.getMinutes(),
  );
  const endTimeUntis = formatTimeToUntis(
    roomEndTime.getHours(),
    roomEndTime.getMinutes(),
  );

  const [searchPerformed, setSearchPerformed] = useState(false);

  const {
    data: freeRooms = [],
    isLoading,
    isFetching,
    error,
    update: updateFreeRooms,
    retry: retryFreeRooms,
  } = useFreeRooms(dateUntis, startTimeUntis, endTimeUntis, selectedBuilding, {
    enabled: searchPerformed,
  });

  const searchFreeRooms = async () => {
    updateFreeRooms(dateUntis, startTimeUntis, endTimeUntis, selectedBuilding);
    if (!searchPerformed) {
      setSearchPerformed(true);
    }
  };

  return (
    <View style={styles.container}>
      <RoomSearch
        date={roomSearchDate}
        startTime={roomStartTime}
        endTime={roomEndTime}
        selectedBuilding={selectedBuilding}
        freeRooms={freeRooms}
        loading={isLoading || isFetching}
        error={error}
        searchPerformed={searchPerformed}
        onSearch={searchFreeRooms}
        onRetry={retryFreeRooms}
        onDateChange={setRoomSearchDate}
        onStartTimeChange={setRoomStartTime}
        onEndTimeChange={setRoomEndTime}
        onBuildingChange={setSelectedBuilding}
        onBack={() => {
          if (router.canGoBack()) {
            router.back();
          } else {
            router.navigate("/untis/timetable");
          }
        }}
      />
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
  });
