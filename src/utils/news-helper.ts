import AsyncStorage from "@react-native-async-storage/async-storage";
import { useTranslation } from "react-i18next";
import { Alert } from "react-native";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { CookieSelection, saveCookieSelection } from "./cookies-helper";

const COOKIE_CONSENT_KEY = "webview_cookie_consent";

export type CookieConsent = "accept" | "reject";

export function useAskForCookieConsent() {
    const { t } = useTranslation();
    const queryClient = useQueryClient();

    const { data: existing } = useQuery({
        queryKey: ["cookieConsent"], queryFn: loadCookieConsent,
        staleTime: Infinity,
        networkMode: "always",
    });

    //Notice of cookie functionality should not really change
    if (existing) return () => Promise.resolve(existing);

    return async function askForCookieConsent(): Promise<CookieConsent> {
        return new Promise<CookieConsent>((resolve) => {
            Alert.alert(
                t("cookieConsent.title"),
                t("cookieConsent.message"),
                [
                    {
                        text: t("cookieConsent.reject"),
                        style: "cancel",
                        onPress: async () => {
                            await saveCookieConsent("reject");
                            queryClient.setQueryData(["cookieConsent"], "reject");
                            resolve("reject");
                        },
                    },
                    {
                        text: t("cookieConsent.accept"),
                        onPress: async () => {
                            const sel = new CookieSelection(["essential", "externalContent"]);
                            await Promise.all([await saveCookieConsent("accept"), await saveCookieSelection(sel)]);
                            queryClient.setQueryData(["cookieConsent"], "accept");
                            queryClient.setQueryData(["cookieSelection"], sel);
                            resolve("accept");
                        },
                    },
                ],
                { cancelable: false }
            );
        });
    };
}

export async function loadCookieConsent(): Promise<CookieConsent | null> {
    const saved = await AsyncStorage.getItem(COOKIE_CONSENT_KEY);
    if (saved === "accept" || saved === "reject") return saved;
    return null;
}

export async function saveCookieConsent(consent: CookieConsent) {
    await AsyncStorage.setItem(COOKIE_CONSENT_KEY, consent);
}