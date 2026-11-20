import { useAppTheme } from "@/contexts/theme-context";
import { type Href, Redirect, useLocalSearchParams } from "expo-router";
import type { ReactNode } from "react";
import { StyleSheet, View } from "react-native";
import { DEFAULT_LOCATION, isLocationKey, type LocationKey } from "./locations";
import { MensaHeader, MensaHeaderDropdown } from "./mensa-header";

export function useMensaLocation(): LocationKey | null {
  const { location } = useLocalSearchParams<{ location: string }>();
  return isLocationKey(location) ? location : null;
}

export function MensaDefaultRedirect() {
  return <Redirect href={menuHref(DEFAULT_LOCATION)} />;
}

export const menuHref = (location: LocationKey): Href => ({
  pathname: "/mensa/[location]",
  params: { location },
});

export const hoursHref = (location: LocationKey): Href => ({
  pathname: "/mensa/[location]/hours",
  params: { location },
});

type MensaScreenProps = {
  location: LocationKey;
  hrefFor: (key: LocationKey) => Href;
  action: ReactNode;
  children: ReactNode;
};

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
