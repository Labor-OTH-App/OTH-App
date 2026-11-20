import { ITEMS_BY_KEY } from "@/components/mensa/locations";
import { MensaHeaderLink } from "@/components/mensa/mensa-header";
import {
  hoursHref,
  MensaDefaultRedirect,
  MensaScreen,
  menuHref,
  useMensaLocation,
} from "@/components/mensa/mensa-screen";
import { MensaWebView } from "@/components/mensa/mensa-webview";
import { HOURS_STYLE_JS } from "@/components/mensa/webview-scripts";
import { getMensaInfoUrl } from "@/config/mensa";

export default function MensaHoursScreen() {
  const location = useMensaLocation();

  if (!location) {
    return <MensaDefaultRedirect />;
  }

  return (
    <MensaScreen
      location={location}
      hrefFor={hoursHref}
      action={<MensaHeaderLink href={menuHref(location)} label="✕" />}
    >
      <MensaWebView
        uri={getMensaInfoUrl(ITEMS_BY_KEY[location].infoUrl)}
        injectedJavaScript={HOURS_STYLE_JS}
      />
    </MensaScreen>
  );
}
