import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { Tabs } from "expo-router";
import React from "react";
import { useTranslation } from "react-i18next";
import { Image } from "react-native";

import { HapticTab } from "@/components/haptic-tab";

export default function TabLayout() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: colors.primary,
        tabBarInactiveTintColor: colors.textSecondary,
        tabBarStyle: {
          backgroundColor: colors.background,
          borderTopColor: colors.border,
        },
        headerShown: false,
        tabBarButton: HapticTab,
      }}
    >
      <Tabs.Screen
        name="mensa"
        options={{
          title: t("tabs.mensa"),
          tabBarIcon: ({ color }) => (
            <Image
              source={require("../../assets/icons/nav_menu/mensa.png")}
              style={{ width: 28, height: 28, tintColor: color }}
            />
          ),
        }}
      />
      <Tabs.Screen
        name="untis"
        options={{
          title: t("tabs.webuntis"),
          tabBarIcon: ({ color }) => (
            <Image
              source={require("../../assets/icons/nav_menu/calendar.png")}
              style={{ width: 28, height: 28, tintColor: color }}
            />
          ),
        }}
      />
      <Tabs.Screen
        name="news"
        options={{
          title: t("tabs.news"),
          tabBarIcon: ({ color }) => (
            <Image
              source={require("../../assets/icons/nav_menu/news.png")}
              style={{ width: 28, height: 28, tintColor: color }}
            />
          ),
        }}
      />
      <Tabs.Screen
        name="bus"
        options={{
          title: "Bus",
          tabBarIcon: ({ color }) => (
            <Ionicons name="bus-outline" size={26} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="navigator"
        options={{
          title: "Navigator",
          tabBarIcon: ({ color }) => (
            <Ionicons name="walk-outline" size={26} color={color} />
          ),
        }}
      />
      <Tabs.Screen
        name="settings"
        options={{
          title: t("tabs.settings"),
          tabBarIcon: ({ color }) => (
            <Ionicons name="settings-outline" size={26} color={color} />
          ),
        }}
      />
    </Tabs>
  );
}
