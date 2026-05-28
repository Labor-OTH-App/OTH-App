import {
  Radius,
  Skeleton as SkeletonConfig,
  Spacing,
} from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import React, { useEffect, useState } from "react";
import { Animated, StyleSheet, View } from "react-native";

type SkeletonRowProps = {
  width?: `${number}%` | number;
  height?: number;
  style?: object;
};

export function SkeletonRow({
  width = "100%",
  height = 16,
  style,
}: SkeletonRowProps) {
  const { colorScheme } = useAppTheme();
  const [opacity] = useState(() => new Animated.Value(1));

  useEffect(() => {
    const anim = Animated.loop(
      Animated.sequence([
        Animated.timing(opacity, {
          toValue: 0.4,
          duration: SkeletonConfig.duration / 2,
          useNativeDriver: true,
        }),
        Animated.timing(opacity, {
          toValue: 1,
          duration: SkeletonConfig.duration / 2,
          useNativeDriver: true,
        }),
      ]),
    );
    anim.start();
    return () => anim.stop();
  }, [opacity]);

  const bgColor =
    colorScheme === "dark"
      ? SkeletonConfig.baseColor.dark
      : SkeletonConfig.baseColor.light;

  return (
    <Animated.View
      style={[
        styles.row,
        { width, height, backgroundColor: bgColor, borderRadius: Radius.sm },
        { opacity },
        style,
      ]}
    />
  );
}

export function SkeletonBlock() {
  return (
    <View style={styles.block}>
      <SkeletonRow
        width="60%"
        height={14}
        style={{ marginBottom: Spacing.xs }}
      />
      <SkeletonRow
        width="90%"
        height={18}
        style={{ marginBottom: Spacing.sm }}
      />
      <SkeletonRow
        width="75%"
        height={14}
        style={{ marginBottom: Spacing.xs }}
      />
      <SkeletonRow
        width="85%"
        height={18}
        style={{ marginBottom: Spacing.sm }}
      />
      <SkeletonRow width="50%" height={14} />
    </View>
  );
}

const styles = StyleSheet.create({
  row: {},
  block: {
    paddingVertical: Spacing.sm,
  },
});
