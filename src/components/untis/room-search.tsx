import type { BuildingCode } from "@/config/buildings";
import { useAppTheme } from "@/contexts/theme-context";
import {
  formatDateForDisplay,
  formatTimeForDisplay,
} from "@/utils/untis-helpers";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Alert,
  FlatList,
  Linking,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";
import { DateTimeInput } from "./date-time-input";
import { RoomSelection } from "./room-selection";
import { FEEDBACK_EMAIL } from "@/config/feedback";

export type RoomInfo = {
  id: number;
  name: string;
  longName: string;
};

function createTimeConfirmHandler(onChange: (time: Date) => void) {
  return (selectedTime: Date) => {
    const minutes = Math.round(selectedTime.getMinutes() / 15) * 15;
    selectedTime.setMinutes(minutes);
    onChange(selectedTime);
  };
}

type RoomSearchProps = {
  date: Date;
  startTime: Date;
  endTime: Date;
  selectedBuilding: BuildingCode;
  freeRooms: RoomInfo[];
  loading: boolean;
  error: Error | null;
  searchPerformed: boolean;
  onDateChange: (date: Date) => void;
  onStartTimeChange: (time: Date) => void;
  onEndTimeChange: (time: Date) => void;
  onBuildingChange: (building: BuildingCode) => void;
  onSearch: () => void;
  onRetry: () => void;
};

export function RoomSearch({
  date,
  startTime,
  endTime,
  selectedBuilding,
  freeRooms,
  loading,
  error,
  searchPerformed,
  onDateChange,
  onStartTimeChange,
  onEndTimeChange,
  onBuildingChange,
  onSearch,
  onRetry,
}: RoomSearchProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t, i18n } = useTranslation();
  const dateLocale = i18n.language === "de" ? "de-DE" : "en-US";

  const displayData = searchPerformed && !loading && !error;

  const showRoomsearchInfo = () => {
    const mailtoUrl = `mailto:${FEEDBACK_EMAIL}?subject=${encodeURIComponent(
      t("untis.roomSearch.info_alert.subject"),
    )}`;

    Alert.alert(
      t("untis.roomSearch.info_alert.title"),
      t("untis.roomSearch.info_alert.message", { email: FEEDBACK_EMAIL }),
      [
        {
          text: t("untis.roomSearch.info_alert.close_button"),
          style: "cancel",
        },
        {
          text: t("untis.roomSearch.info_alert.email_button"),
          onPress: () => {
            void Linking.openURL(mailtoUrl);
          },
        },
      ],
    );
  };

  return (
    <FlatList
      style={styles.container}
      data={displayData ? freeRooms : []}
      renderItem={({ item }) => <FreeRoom room={item} />}
      keyExtractor={({ id }) => id.toString()}
      contentContainerStyle={styles.results}
      ListHeaderComponent={
        <>
          <View style={styles.headerRow}>
            <Text style={styles.title}>{t("untis.roomSearch.title")}</Text>
            <Pressable style={styles.infoButton} onPress={showRoomsearchInfo}>
              <Text style={styles.primaryButtonText}>ⓘ</Text>
            </Pressable>
          </View>
          <RoomSearchForm
            date={date}
            startTime={startTime}
            endTime={endTime}
            selectedBuilding={selectedBuilding}
            onDateChange={onDateChange}
            onStartTimeChange={onStartTimeChange}
            onEndTimeChange={onEndTimeChange}
            onBuildingChange={onBuildingChange}
            onSearch={onSearch}
            loading={loading}
          />
          {displayData && (
            <>
              <Text style={styles.resultsTitle}>
                {t("untis.roomSearch.results_count", {
                  count: freeRooms.length,
                })}
              </Text>
              <Text style={styles.resultsSubtitle}>
                {formatDateForDisplay(date, dateLocale)},{" "}
                {formatTimeForDisplay(
                  startTime.getHours(),
                  startTime.getMinutes(),
                )}{" "}
                -{" "}
                {formatTimeForDisplay(endTime.getHours(), endTime.getMinutes())}
              </Text>
            </>
          )}
        </>
      }
      ListEmptyComponent={
        <EmptyComponent
          searchPerformed={searchPerformed}
          loading={loading}
          error={error}
          onRetry={onRetry}
        />
      }
    />
  );
}
type EmptyComponentProps = {
  searchPerformed: RoomSearchProps["searchPerformed"];
  loading: RoomSearchProps["loading"];
  error: RoomSearchProps["error"];
  onRetry: RoomSearchProps["onRetry"];
};
function EmptyComponent({
  searchPerformed,
  loading,
  error,
  onRetry,
}: EmptyComponentProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  if (!searchPerformed) {
    return null;
  }

  if (loading) {
    return (
      <ActivityIndicator
        size="large"
        color={colors.primary}
        style={{ marginTop: 20 }}
      />
    );
  }

  if (error) {
    return <SearchError error={error} onRetry={onRetry} />;
  }

  return (
    <Text style={styles.noRoomsText}>{t("untis.roomSearch.no_rooms")}</Text>
  );
}

type RoomSearchFormProps = {
  date: RoomSearchProps["date"];
  startTime: RoomSearchProps["startTime"];
  endTime: RoomSearchProps["endTime"];
  selectedBuilding: RoomSearchProps["selectedBuilding"];
  onDateChange: RoomSearchProps["onDateChange"];
  onStartTimeChange: RoomSearchProps["onStartTimeChange"];
  onEndTimeChange: RoomSearchProps["onEndTimeChange"];
  onBuildingChange: RoomSearchProps["onBuildingChange"];
  onSearch: RoomSearchProps["onSearch"];
  loading: RoomSearchProps["loading"];
};
function RoomSearchForm({
  date,
  startTime,
  endTime,
  selectedBuilding,
  onDateChange,
  onStartTimeChange,
  onEndTimeChange,
  onBuildingChange,
  onSearch,
  loading,
}: RoomSearchFormProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  const handleStartTimeConfirm = createTimeConfirmHandler(onStartTimeChange);
  const handleEndTimeConfirm = createTimeConfirmHandler(onEndTimeChange);

  return (
    <View style={styles.form}>
      <DateTimeInput
        title={t("untis.roomSearch.date")}
        date={date}
        mode="date"
        onConfirm={onDateChange}
      />

      <DateTimeInput
        title={t("untis.roomSearch.from")}
        date={startTime}
        mode="time"
        onConfirm={handleStartTimeConfirm}
        minuteInterval={15}
      />

      <DateTimeInput
        title={t("untis.roomSearch.to")}
        date={endTime}
        mode="time"
        onConfirm={handleEndTimeConfirm}
        minuteInterval={15}
      />

      <RoomSelection
        selectedBuilding={selectedBuilding}
        onBuildingSelected={onBuildingChange}
      />

      <Pressable
        style={[styles.primaryButton, loading && styles.primaryButtonDisabled]}
        onPress={onSearch}
        disabled={loading}
      >
        <Text style={styles.primaryButtonText}>
          {loading
            ? t("untis.roomSearch.searching")
            : t("untis.roomSearch.search_button")}
        </Text>
      </Pressable>
    </View>
  );
}

type SearchErrorProps = { error: Error; onRetry: () => void };
function SearchError({ onRetry }: SearchErrorProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  return (
    <View style={styles.errorContainer}>
      <Text style={styles.errorTitle}>{t("untis.roomSearch.error_title")}</Text>
      <Text style={styles.errorText}>
        {t("untis.roomSearch.error_message")}
      </Text>
      <Pressable style={styles.retryButton} onPress={onRetry}>
        <Text style={styles.retryButtonText}>
          {t("untis.roomSearch.retry_button")}
        </Text>
      </Pressable>
    </View>
  );
}

type FreeRoomProps = { room: RoomInfo };
function FreeRoom({ room: { name, longName } }: FreeRoomProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  return (
    <View style={styles.roomItem}>
      <Text style={styles.roomName}>{name}</Text>
      {longName !== name && <Text style={styles.roomLongName}>{longName}</Text>}
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
    },
    headerRow: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      width: "100%",
    },
    title: {
      fontSize: 20,
      fontWeight: "600",
      color: colors.text,
      textAlign: "center",
    },
    form: {
      marginBottom: 20,
    },
    label: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 8,
      marginTop: 12,
    },
    primaryButton: {
      backgroundColor: colors.primary,
      paddingVertical: 14,
      paddingHorizontal: 20,
      borderRadius: 8,
      alignItems: "center",
      justifyContent: "center",
      marginTop: 20,
    },
    infoButton: {
      width: 36,
      height: 36,
      borderRadius: 8,
      backgroundColor: colors.primary,
      alignItems: "center",
      justifyContent: "center",
    },
    primaryButtonDisabled: {
      opacity: 0.6,
    },
    primaryButtonText: {
      color: "#fff",
      fontSize: 16,
      fontWeight: "600",
    },
    results: {
      padding: 16,
      paddingBottom: 48,
    },
    resultsTitle: {
      fontSize: 16,
      fontWeight: "600",
      color: colors.text,
      marginBottom: 4,
    },
    resultsSubtitle: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    roomItem: {
      paddingVertical: 12,
      paddingHorizontal: 12,
      borderBottomWidth: 1,
      borderBottomColor: colors.border,
      backgroundColor: colors.cardBackground,
    },
    roomName: {
      fontSize: 16,
      fontWeight: "600",
      color: colors.text,
    },
    roomLongName: {
      fontSize: 13,
      color: colors.textSecondary,
      marginTop: 2,
    },
    noRoomsText: {
      textAlign: "center",
      marginTop: 40,
      color: colors.textSecondary,
      fontSize: 14,
    },
    errorContainer: {
      marginTop: 20,
      padding: 16,
      borderRadius: 12,
      borderWidth: 1,
      borderColor: colors.error + "40",
      backgroundColor: colors.error + "10",
    },
    errorTitle: {
      fontSize: 16,
      fontWeight: "700",
      color: colors.error,
      marginBottom: 8,
    },
    errorText: {
      fontSize: 14,
      color: colors.text,
      lineHeight: 20,
    },
    retryButton: {
      alignSelf: "flex-start",
      marginTop: 16,
      paddingHorizontal: 16,
      paddingVertical: 12,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    retryButtonText: {
      color: "#fff",
      fontSize: 16,
      fontWeight: "600",
    },
  });
