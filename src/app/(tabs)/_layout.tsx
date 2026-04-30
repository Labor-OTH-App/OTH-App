import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { Tabs } from "expo-router";
import React from "react";
import { useTranslation } from "react-i18next";
import { Image, StyleSheet, View } from "react-native";

import { HapticTab } from "@/components/haptic-tab";
import { TabBar } from "@/constants/design";

export default function TabLayout() {
  const { colors, primaryColor } = useAppTheme();
  const { t } = useTranslation();

  return (
    <Tabs
      screenOptions={{
        tabBarActiveTintColor: colors.text,
        tabBarInactiveTintColor: colors.textSecondary,
        tabBarStyle: {
          backgroundColor: colors.tabBarBackground,
          borderTopColor: colors.tabBarBorder,
          borderTopWidth: StyleSheet.hairlineWidth,
          height: TabBar.height,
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
              <Ionicons name={focused ? "home" : "home-outline"} size={TabBar.iconSize} color={color} />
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
              <Image
                source={require("../../assets/icons/nav_menu/mensa.png")}
                style={{ width: TabBar.iconSize, height: TabBar.iconSize, tintColor: color }}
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
              <Image
                source={require("../../assets/icons/nav_menu/calendar.png")}
                style={{ width: TabBar.iconSize, height: TabBar.iconSize, tintColor: color }}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="news"
        options={{
          title: t("tabs.news"),
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Image
                source={require("../../assets/icons/nav_menu/news.png")}
                style={{ width: TabBar.iconSize, height: TabBar.iconSize, tintColor: color }}
              />
            </TabIcon>
          ),
        }}
      />
      <Tabs.Screen
        name="bus"
        options={{
          title: "Bus",
          tabBarIcon: ({ color, focused }) => (
            <TabIcon focused={focused} primaryColor={primaryColor}>
              <Ionicons name={focused ? "bus" : "bus-outline"} size={TabBar.iconSize} color={color} />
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
              <Ionicons name={focused ? "ellipsis-horizontal-circle" : "ellipsis-horizontal-circle-outline"} size={TabBar.iconSize} color={color} />
            </TabIcon>
          ),
        }}
      />
      {/* Hide old settings route */}
      <Tabs.Screen
        name="settings"
        options={{ href: null }}
      />
    </Tabs>
  );
}

function TabIcon({
  focused,
  primaryColor,
  children,
}: {
  focused: boolean;
  primaryColor: string;
  children: React.ReactNode;
}) {
  return (
    <View style={tabIconStyles.wrap}>
      {children}
      {focused && (
        <View style={[tabIconStyles.dot, { backgroundColor: primaryColor }]} />
      )}
    </View>
  );
}

const tabIconStyles = StyleSheet.create({
  wrap: {
    alignItems: "center",
    justifyContent: "center",
    gap: 2,
  },
  dot: {
    width: 4,
    height: 4,
    borderRadius: 2,
  },
});
