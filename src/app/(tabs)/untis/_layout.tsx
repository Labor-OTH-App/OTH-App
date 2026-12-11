import { Stack } from "expo-router";

export const unstable_settings = {
  anchor: "(timetable)",
};

export default function UntisLayout() {
  return (
    <Stack screenOptions={{ headerShown: false, animation: "none" }}>
      <Stack.Screen name="index" />
      <Stack.Screen name="(timetable)" />
      <Stack.Screen name="(room)" />
    </Stack>
  );
}
