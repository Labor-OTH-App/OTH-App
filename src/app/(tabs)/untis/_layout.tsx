import { useAppTheme } from "@/contexts/theme-context";
import { useAutologin as useUntisAutologin } from "@/utils/untis-autologin";
import { Stack } from "expo-router";
import { ActivityIndicator, View, StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export default function UntisLayout() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { isLoggedIn, isLoading } = useUntisAutologin();

  if (isLoading) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color={colors.primary} />
        </View>
      </SafeAreaView>
    );
  }

  return (
    <Stack screenOptions={{ headerShown: false, animation: "none" }}>
      <Stack.Protected guard={isLoggedIn}>
        <Stack.Screen name="(timetable)" />
        <Stack.Screen name="index" />
        <Stack.Screen name="(room)" />
      </Stack.Protected>
      <Stack.Protected guard={!isLoggedIn}>
        <Stack.Screen name="login" />
      </Stack.Protected>
    </Stack>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    loadingContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
    },
  });
