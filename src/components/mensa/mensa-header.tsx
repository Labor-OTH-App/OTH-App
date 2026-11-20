import { useAppTheme } from "@/contexts/theme-context";
import { type Href, Link } from "expo-router";
import { Fragment, type ReactNode, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Pressable,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from "react-native";
import { ITEMS_BY_KEY, LOCATIONS, type LocationKey } from "./locations";

// Same pressed feedback as the Pressable's `styles.pressed` (opacity 0.9).
// Link's asChild Slot can't handle style functions, so linked items use this.
const PRESSED_OPACITY = 0.9;

/**
 * Header row of the Mensa routes. Compose it from the parts below:
 *
 * ```tsx
 * <MensaHeader>
 *   <MensaHeaderDropdown location={location} hrefFor={(key) => …} />
 *   <MensaHeaderLink href={…} label="🕒" />
 * </MensaHeader>
 * ```
 */
export function MensaHeader({ children }: { children: ReactNode }) {
  const styles = useStyles();
  return <View style={styles.row}>{children}</View>;
}

type MensaHeaderDropdownProps = {
  location: LocationKey;
  /** Target route for each location entry. */
  hrefFor: (key: LocationKey) => Href;
};

/** Location picker. Each entry links to `hrefFor(key)`. */
export function MensaHeaderDropdown({
  location,
  hrefFor,
}: MensaHeaderDropdownProps) {
  const { t } = useTranslation();
  const styles = useStyles();
  const [open, setOpen] = useState(false);
  const close = () => setOpen(false);

  // Fragment: the button and the absolutely positioned list are laid out
  // directly in the header row, so the list spans the full row width.
  return (
    <>
      <Pressable
        onPress={() => setOpen((o) => !o)}
        style={({ pressed }) => [
          styles.dropdownButton,
          pressed && styles.pressed,
        ]}
      >
        <Text style={styles.dropdownLabel}>
          {t(ITEMS_BY_KEY[location].label)}
        </Text>
        <Text style={[styles.chevron, open && styles.chevronUp]}>▾</Text>
      </Pressable>

      {open && (
        <View style={styles.dropdownList}>
          {LOCATIONS.map(({ label, items }) => (
            <View key={label}>
              <View style={styles.sectionHeader}>
                <Text style={styles.sectionHeaderText}>{t(label)}</Text>
              </View>
              {items.map(({ key, label: itemLabel }) => {
                const active = key === location;
                const item = (
                  <TouchableOpacity
                    onPress={close}
                    activeOpacity={PRESSED_OPACITY}
                    style={StyleSheet.flatten([
                      styles.dropdownItem,
                      active && styles.dropdownItemActive,
                    ])}
                  >
                    <Text
                      style={[
                        styles.dropdownItemText,
                        active && styles.dropdownItemTextActive,
                      ]}
                    >
                      {t(itemLabel)}
                    </Text>
                    {active && <Text style={styles.checkmark}>✓</Text>}
                  </TouchableOpacity>
                );

                // The current location only closes the dropdown
                if (active) {
                  return <Fragment key={key}>{item}</Fragment>;
                }

                return (
                  <Link key={key} href={hrefFor(key)} replace asChild>
                    {item}
                  </Link>
                );
              })}
            </View>
          ))}
        </View>
      )}
    </>
  );
}

type MensaHeaderLinkProps = {
  href: Href;
  label: string;
};

/** Square icon button in the header row that links to `href`. */
export function MensaHeaderLink({ href, label }: MensaHeaderLinkProps) {
  const styles = useStyles();
  return (
    <Link href={href} replace asChild>
      <TouchableOpacity
        activeOpacity={PRESSED_OPACITY}
        style={styles.iconButton}
      >
        <Text style={styles.iconButtonText}>{label}</Text>
      </TouchableOpacity>
    </Link>
  );
}

function useStyles() {
  const { colors } = useAppTheme();
  return createStyles(colors);
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    row: {
      flexDirection: "row",
      alignItems: "stretch",
      padding: 8,
      gap: 8,
      backgroundColor: colors.headerBackground,
      // Keep the absolutely positioned dropdown above the route content below
      zIndex: 100,
    },
    pressed: {
      opacity: 0.9,
    },
    dropdownButton: {
      flex: 1,
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 10,
      paddingHorizontal: 14,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    dropdownLabel: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 15,
    },
    chevron: {
      color: "#fff",
      fontSize: 24,
    },
    chevronUp: {
      transform: [{ rotate: "180deg" }],
    },
    dropdownList: {
      position: "absolute",
      top: 56,
      left: 8,
      right: 8,
      zIndex: 100,
      backgroundColor: colors.surface,
      borderRadius: 8,
      overflow: "hidden",
      shadowColor: "#000",
      shadowOffset: { width: 0, height: 2 },
      shadowOpacity: 0.12,
      shadowRadius: 4,
      elevation: 10,
    },
    dropdownItem: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.background,
    },
    dropdownItemActive: {
      backgroundColor: colors.primary + "22",
    },
    dropdownItemText: {
      color: colors.text,
      fontWeight: "600",
    },
    dropdownItemTextActive: {
      color: colors.primary,
    },
    checkmark: {
      color: colors.primary,
    },
    sectionHeader: {
      paddingVertical: 6,
      paddingHorizontal: 16,
      backgroundColor: colors.background,
    },
    sectionHeaderText: {
      fontSize: 11,
      fontWeight: "700",
      letterSpacing: 0.8,
      textTransform: "uppercase",
      color: colors.primary,
    },
    iconButton: {
      alignSelf: "stretch",
      justifyContent: "center",
      alignItems: "center",
      paddingHorizontal: 12,
      backgroundColor: colors.primary,
      borderRadius: 8,
      width: 48,
    },
    iconButtonText: {
      color: "#fff",
      fontSize: 16,
    },
  });
