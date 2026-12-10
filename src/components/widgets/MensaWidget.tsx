import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import type { LocationKey } from "@/components/mensa/locations";
import { useMensaData, type MensaLocation } from "@/services/mensa-service";
import { appDateLocale } from "@/utils/untis-helpers";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { useTranslation } from "react-i18next";
import { StyleSheet, Text, View } from "react-native";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";

const ROUTE_LOCATION: Record<MensaLocation, LocationKey> = {
  seyboth: "seyboth",
  pruefening: "cafeteria_pruefening",
};

type MensaWidgetProps = {
  location?: MensaLocation;
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function MensaWidget({
  location = "seyboth",
  editMode,
  dragHandle,
}: MensaWidgetProps) {
  const { colors } = useAppTheme();
  const { t, i18n } = useTranslation();
  const { data, loading } = useMensaData(location);

  const isError = !loading && (!data || data.type === "error");
  const isClosed = !loading && data?.type === "closed";

  const todayISO = new Date().toISOString().split("T")[0];
  const isFutureDay = data?.type === "meals" && data.date !== todayISO;
  const futureDateLabel = isFutureDay
    ? t("widgets.mensa.next_day", {
        date: new Date(data.date + "T12:00:00").toLocaleDateString(
          i18n.language,
          {
            weekday: "long",
            day: "numeric",
            month: "long",
          },
        ),
      })
    : null;

  const s = styles(colors);

  return (
    <WidgetShell
      title={t("tabs.mensa")}
      icon={
        <Ionicons
          name="restaurant-outline"
          size={18}
          color={colors.textSecondary}
        />
      }
      targetRoute={`/mensa/${ROUTE_LOCATION[location]}`}
      editMode={editMode}
      dragHandle={dragHandle}
      isQuickLink={isError}
      quickLinkLabel={t("widgets.open_full")}
    >
      {loading ? (
        <SkeletonBlock />
      ) : isClosed ? (
        <View style={s.closedRow}>
          <Ionicons
            name="moon-outline"
            size={18}
            color={colors.textSecondary}
          />
          <Text style={s.closedText}>{t("widgets.mensa.closed")}</Text>
        </View>
      ) : data?.type === "meals" ? (
        <>
          {futureDateLabel && (
            <Text style={s.nextDayLabel}>{futureDateLabel}</Text>
          )}
          {(() => {
            const hauptgerichte = data.meals.filter(
              (meal) => meal.category.toLowerCase() === "hauptgerichte",
            );
            return (
              <>
                {hauptgerichte.map((meal) => (
                  <View key={meal.id} style={s.row}>
                    <View style={s.rowLeft}>
                      <Text style={s.category} numberOfLines={1}>
                        {meal.category}
                      </Text>
                      <Text style={s.mealName} numberOfLines={2}>
                        {meal.name}
                      </Text>
                    </View>
                    {meal.prices.students != null && (
                      <Text style={s.price}>
                        {meal.prices.students.toLocaleString(
                          appDateLocale(i18n.language),
                          { style: "currency", currency: "EUR" },
                        )}
                      </Text>
                    )}
                  </View>
                ))}
                {data.meals.length > 3 && (
                  <Text style={s.more}>
                    +{data.meals.length - 3} {t("widgets.mensa.more")}
                  </Text>
                )}
              </>
            );
          })()}
        </>
      ) : null}
    </WidgetShell>
  );
}

const styles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    row: {
      flexDirection: "row",
      alignItems: "flex-start",
      justifyContent: "space-between",
      paddingVertical: Spacing.sm,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
      gap: Spacing.sm,
    },
    rowLeft: {
      flex: 1,
    },
    category: {
      fontSize: FontSize.xs,
      color: colors.textSecondary,
      fontWeight: FontWeight.medium,
      textTransform: "uppercase",
      letterSpacing: 0.3,
      marginBottom: 2,
    },
    mealName: {
      fontSize: FontSize.base,
      color: colors.text,
      fontWeight: FontWeight.regular,
    },
    price: {
      fontSize: FontSize.sm,
      color: colors.primary,
      fontWeight: FontWeight.semibold,
      minWidth: 52,
      textAlign: "right",
      marginTop: 2,
    },
    closedRow: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: Spacing.sm,
      paddingVertical: Spacing.lg,
    },
    closedText: {
      fontSize: FontSize.base,
      color: colors.textSecondary,
    },
    more: {
      fontSize: FontSize.xs,
      color: colors.textSecondary,
      textAlign: "center",
      paddingTop: Spacing.sm,
    },
    nextDayLabel: {
      fontSize: FontSize.xs,
      color: colors.primary,
      fontWeight: FontWeight.medium,
      marginBottom: Spacing.sm,
    },
  });
