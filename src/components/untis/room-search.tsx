import type { BuildingCode } from "@/config/buildings";
import { FEEDBACK_EMAIL } from "@/config/feedback";
import {
  IconButton,
  PageTitle,
  PrimaryButton,
  RowItem,
  SectionHeader,
  SettingsCard,
} from "@/components/ui/shared";
import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import {
  appDateLocale,
  formatDateForDisplay,
  formatTimeForDisplay,
} from "@/utils/untis-helpers";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Alert,
  FlatList,
  Linking,
  StyleSheet,
  Text,
  View,
} from "react-native";
import { DateTimeInput } from "./date-time-input";
import { RoomSelection } from "./room-selection";
import { WebUntisPublicAccessError } from "@/services/webuntis-client";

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
  onBack?: () => void;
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
  onBack,
}: RoomSearchProps) {
  const { colors } = useAppTheme();
  const { t, i18n } = useTranslation();
  const dateLocale = appDateLocale(i18n.language);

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
      contentContainerStyle={styles.content}
      data={[]}
      renderItem={() => null}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
      ListHeaderComponent={
        <>
          <View style={styles.headerRow}>
            {onBack && (
              <IconButton
                name="chevron-back"
                onPress={onBack}
                accessibilityLabel={t("untis.back")}
              />
            )}
            <PageTitle style={styles.title}>
              {t("untis.roomSearch.title")}
            </PageTitle>
            <IconButton
              name="information-circle-outline"
              onPress={showRoomsearchInfo}
              accessibilityLabel={t("untis.roomSearch.info_alert.title")}
            />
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
          {searchPerformed && loading && (
            <ActivityIndicator
              size="large"
              color={colors.primary}
              style={styles.loading}
            />
          )}
          {searchPerformed && error && (
            <SearchError error={error} onRetry={onRetry} />
          )}
          {displayData && (
            <>
              <SectionHeader
                label={t("untis.roomSearch.results_count", {
                  count: freeRooms.length,
                })}
              />
              <Text
                style={[
                  styles.resultsSubtitle,
                  { color: colors.textSecondary },
                ]}
              >
                {formatDateForDisplay(date, dateLocale)},{" "}
                {formatTimeForDisplay(
                  startTime.getHours(),
                  startTime.getMinutes(),
                )}{" "}
                -{" "}
                {formatTimeForDisplay(endTime.getHours(), endTime.getMinutes())}
              </Text>
              {freeRooms.length === 0 ? (
                <Text
                  style={[styles.noRoomsText, { color: colors.textSecondary }]}
                >
                  {t("untis.roomSearch.no_rooms")}
                </Text>
              ) : (
                <SettingsCard>
                  {freeRooms.map((room, index) => (
                    <FreeRoom
                      key={room.id}
                      room={room}
                      hideDivider={index === freeRooms.length - 1}
                    />
                  ))}
                </SettingsCard>
              )}
            </>
          )}
        </>
      }
    />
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
  const { t } = useTranslation();

  const handleStartTimeConfirm = createTimeConfirmHandler(onStartTimeChange);
  const handleEndTimeConfirm = createTimeConfirmHandler(onEndTimeChange);

  return (
    <View>
      <SettingsCard>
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
          hideDivider
        />
      </SettingsCard>
      <View style={styles.buttonWrap}>
        <PrimaryButton
          label={
            loading
              ? t("untis.roomSearch.searching")
              : t("untis.roomSearch.search_button")
          }
          onPress={onSearch}
          disabled={loading}
        />
      </View>
    </View>
  );
}

type SearchErrorProps = { error: Error; onRetry: () => void };
function SearchError({ error, onRetry }: SearchErrorProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  return (
    <View
      style={[
        styles.errorContainer,
        { borderColor: colors.error, backgroundColor: colors.cardBackground },
      ]}
    >
      <Text style={[styles.errorTitle, { color: colors.error }]}>
        {t("untis.roomSearch.error_title")}
      </Text>
      <Text style={[styles.errorText, { color: colors.text }]}>
        {error instanceof WebUntisPublicAccessError
          ? t("errors.public_access_disabled")
          : t("untis.roomSearch.error_message")}
      </Text>
      <PrimaryButton
        label={t("untis.roomSearch.retry_button")}
        onPress={onRetry}
        style={styles.retryButton}
      />
    </View>
  );
}

type FreeRoomProps = { room: RoomInfo; hideDivider: boolean };
function FreeRoom({ room: { name, longName }, hideDivider }: FreeRoomProps) {
  return (
    <RowItem
      label={name}
      subtitle={longName !== name ? longName : undefined}
      hideDivider={hideDivider}
    />
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  content: {
    paddingBottom: Spacing.xxl,
  },
  headerRow: {
    flexDirection: "row",
    alignItems: "center",
    paddingLeft: Spacing.base,
    paddingRight: Spacing.base,
    marginTop: Spacing.md,
    marginBottom: Spacing.xs,
    gap: Spacing.sm,
  },
  title: {
    flex: 1,
    marginTop: 0,
    marginBottom: 0,
    marginLeft: 0,
    marginRight: 0,
  },
  buttonWrap: {
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.md,
  },
  loading: {
    marginTop: Spacing.lg,
  },
  resultsSubtitle: {
    fontSize: FontSize.sm,
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.sm,
  },
  noRoomsText: {
    textAlign: "center",
    marginTop: Spacing.xl,
    fontSize: FontSize.sm,
  },
  errorContainer: {
    marginTop: Spacing.lg,
    marginHorizontal: Spacing.base,
    padding: Spacing.base,
    borderRadius: Radius.lg,
    borderWidth: StyleSheet.hairlineWidth,
  },
  errorTitle: {
    fontSize: FontSize.base,
    fontWeight: FontWeight.bold,
    marginBottom: Spacing.sm,
  },
  errorText: {
    fontSize: FontSize.sm,
    lineHeight: 20,
  },
  retryButton: {
    alignSelf: "flex-start",
    marginTop: Spacing.base,
  },
});
