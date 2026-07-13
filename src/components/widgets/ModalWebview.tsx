import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { shouldAllowWebViewNavigation } from "@/utils/url-opening";
import { Ionicons } from "@expo/vector-icons";
import {
  Modal,
  View,
  Text,
  Pressable,
  type ModalProps,
  StyleSheet,
} from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import WebView from "react-native-webview";

export type ModalWebViewProps = {
  uri: string | null;
  title: string;
  visible: ModalProps["visible"];
  onRequestClose: ModalProps["onRequestClose"];
};
export function ModalWebView({
  uri,
  title,
  visible,
  onRequestClose,
}: ModalWebViewProps) {
  const { colors } = useAppTheme();
  const inset = useSafeAreaInsets();
  const s = styles(colors, inset);
  return (
    <Modal
      visible={visible}
      animationType="slide"
      onRequestClose={onRequestClose}
      transparent
    >
      <View style={s.modal}>
        <View style={s.modalHeader}>
          <Text style={s.modalTitle} numberOfLines={1}>
            {title}
          </Text>
          <Pressable onPress={onRequestClose} hitSlop={12}>
            <Ionicons name="close" size={24} color={colors.text} />
          </Pressable>
        </View>
        {uri && (
          <WebView
            source={{ uri }}
            startInLoadingState
            javaScriptEnabled
            onShouldStartLoadWithRequest={({ url }) =>
              shouldAllowWebViewNavigation(url, uri)
            }
            style={{ flex: 1 }}
          />
        )}
      </View>
    </Modal>
  );
}

const styles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  { top, bottom }: ReturnType<typeof useSafeAreaInsets>,
) =>
  StyleSheet.create({
    modal: {
      flex: 1,
      backgroundColor: colors.background,
      marginTop: top,
      marginBottom: bottom,
    },
    modalHeader: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.sm,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
    },
    modalTitle: {
      flex: 1,
      fontSize: FontSize.base,
      fontWeight: FontWeight.semibold,
      color: colors.text,
      marginRight: Spacing.sm,
    },
  });
