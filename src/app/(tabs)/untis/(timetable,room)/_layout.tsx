import type { ActiveView } from "@/components/untis";
import { ViewSwitch } from "@/components/untis";
import { Slot, useRouter, usePathname } from "expo-router";
import { View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { useAppTheme } from "@/contexts/theme-context";

export default function UntisSeachTimetableLayout() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const pathname = usePathname();
  const { colors } = useAppTheme();

  // Derive the active view from the current pathname so it stays in sync
  const activeView: ActiveView = pathname
    ? pathname.startsWith("/untis/room")
      ? "raumsuche"
      : "stundenplan"
    : "raumsuche";

  const handleViewChange = (view: ActiveView) => {
    const target = view === "raumsuche" ? "/untis/room" : "/untis/timetable";
    router.navigate(target);
  };

  return (
    <>
      <View
        style={{ height: insets.top, backgroundColor: colors.background }}
      />
      <ViewSwitch activeView={activeView} onViewChange={handleViewChange} />
      <Slot />
    </>
  );
}
