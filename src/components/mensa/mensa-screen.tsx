import { useAppTheme } from "@/contexts/theme-context";
import { type Href, Redirect, useLocalSearchParams } from "expo-router";
import type { ReactNode } from "react";
import { StyleSheet, View } from "react-native";
import { DEFAULT_LOCATION, isLocationKey, type LocationKey } from "./locations";
import { MensaHeader, MensaHeaderDropdown } from "./mensa-header";

/** Returns the `[location]` route param if it is a known location, else null. */
export function useMensaLocation(): LocationKey | null {
  const { location } = useLocalSearchParams<{ location: string }>();
  return isLocationKey(location) ? location : null;
}

/** Redirects to the default Mensa location. */
export function MensaDefaultRedirect() {
  return <Redirect href={menuHref(DEFAULT_LOCATION)} />;
}

/** Route of a location's menu. */
export const menuHref = (location: LocationKey): Href => ({
  pathname: "/mensa/[location]",
  params: { location },
});

/** Route of a location's opening hours. */
export const hoursHref = (location: LocationKey): Href => ({
  pathname: "/mensa/[location]/hours",
  params: { location },
});

type MensaScreenProps = {
  location: LocationKey;
  /** Where a dropdown entry links to, so each route keeps its own view. */
  hrefFor: (key: LocationKey) => Href;
  /** Route-specific button(s) next to the dropdown. */
  action: ReactNode;
  children: ReactNode;
};

/** Shared Mensa screen frame: location header above the route's content. */
export function MensaScreen({
  location,
  hrefFor,
  action,
  children,
}: MensaScreenProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  return (
    <View style={styles.container}>
      <MensaHeader>
        <MensaHeaderDropdown location={location} hrefFor={hrefFor} />
        {action}
      </MensaHeader>
      <View style={styles.content}>{children}</View>
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    content: {
      flex: 1,
    },
  });
