import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { Tabs } from "expo-router";
import React from "react";
import { useTranslation } from "react-i18next";
import { StyleSheet, View } from "react-native";

import { HapticTab } from "@/components/haptic-tab";
import { TabBar } from "@/constants/design";

export default function TabLayout() {
  const { colors, primaryColor } = useAppTheme();
  const { t } = useTranslation();

  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: primaryColor,
        tabBarInactiveTintColor: colors.textSecondary,
        tabBarStyle: {
          backgroundColor: colors.tabBarBackground,
          borderTopColor: colors.tabBarBorder,
          borderTopWidth: StyleSheet.hairlineWidth,
        },
        tabBarLabelStyle: {
          fontSize: 10,
          marginBottom: 4,
        },
        headerShown: false,
        tabBarButton: HapticTab,
      }}
    >
      <Tabs.Screen
        name="home"
        options={{
          title: t("tabs.home"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons
                name={focused ? "home" : "home-outline"}
                size={TabBar.iconSize}
                color={String(color ?? primaryColor)}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="mensa"
        options={{
          title: t("tabs.mensa"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons
                name={focused ? "restaurant" : "restaurant-outline"}
                size={TabBar.iconSize}
                color={String(color ?? primaryColor)}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="untis"
        options={{
          title: t("tabs.webuntis"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons
                name={focused ? "calendar" : "calendar-outline"}
                size={TabBar.iconSize}
                color={String(color ?? primaryColor)}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="bus"
        options={{
          title: t("tabs.bus"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons
                name={focused ? "bus" : "bus-outline"}
                size={TabBar.iconSize}
                color={String(color ?? primaryColor)}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="more"
        options={{
          title: t("tabs.more"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons
                name={
                  focused
                    ? "ellipsis-horizontal-circle"
                    : "ellipsis-horizontal-circle-outline"
                }
                size={TabBar.iconSize}
                color={String(color ?? primaryColor)}
              />
            </TabIcon>
          ),
        }}
      />
      {/* Hide routes that appear on the More screen  */}
      <Tabs.Screen
        name="news"
        options={{ tabBarItemStyle: { display: "none" } }}
      />
      <Tabs.Screen
        name="navigator"
        options={{ tabBarItemStyle: { display: "none" } }}
      />
      <Tabs.Screen
        name="jobboerse"
        options={{ tabBarItemStyle: { display: "none" } }}
      />
    </Tabs>
  );
}

function TabIcon({
  children,
}: {
  focused: boolean;
  primaryColor: string;
  children: React.ReactNode;
}) {
  return <View style={tabIconStyles.wrap}>{children}</View>;
}

const tabIconStyles = StyleSheet.create({
  wrap: {
    alignItems: "center",
    justifyContent: "center",
  },
});
