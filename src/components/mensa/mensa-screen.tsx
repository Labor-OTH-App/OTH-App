import { useAppTheme } from "@/contexts/theme-context";
import { Redirect, useLocalSearchParams } from "expo-router";
import type { ReactNode } from "react";
import { StyleSheet, View } from "react-native";
import { DEFAULT_LOCATION, isLocationKey, type LocationKey } from "./locations";
import {
  MensaHeader,
  MensaHeaderDropdown,
  type MensaPathname,
} from "./mensa-header";

export function useMensaLocation(): LocationKey | null {
  const { location } = useLocalSearchParams<{ location: string }>();
  return isLocationKey(location) ? location : null;
}

export function MensaDefaultRedirect() {
  return <Redirect href={`/mensa/${DEFAULT_LOCATION}`} />;
}

type MensaScreenProps = {
  location: LocationKey;
  pathname: MensaPathname;
  action: ReactNode;
  children: ReactNode;
};

export function MensaScreen({
  location,
  pathname,
  action,
  children,
}: MensaScreenProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  return (
    <View style={styles.container}>
      <MensaHeader>
        <MensaHeaderDropdown location={location} pathname={pathname} />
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
