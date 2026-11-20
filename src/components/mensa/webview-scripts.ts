import { Platform } from "react-native";

// Injected JavaScript to restyle the menu page; needs <head> to exist
const MENU_STYLE_JS = `
  var style = document.createElement('style');
  style.innerHTML = \`body { margin: 0 !important; padding: 0 !important; font-size:clamp(16px, 1.3em, 22px); }
    .panel { display: grid !important; grid-template-columns: repeat(3, 1fr); padding: 20px 0 80px 0; }
    .paItCo-width-5, .paItCo-width-6 { width: auto !important; }
    .panel_item { height: auto !important; padding: 20px 0px 20px 0px; border: 1px solid #ccc; }
    td.ph { font-size:clamp(16px, 1.3em, 22px) }
    table.legende td, td.icontext { font-size:clamp(16px, 1.3em, 22px); }\`;
  document.getElementsByTagName('head')[0].appendChild(style);
`;

// Injected JavaScript to set the viewport meta tag for iOS WebView
const VIEWPORT_JS = `
  (function() {
    var content = 'width=762, user-scalable=yes';
    function apply() {
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.setAttribute('name', 'viewport');
        (document.head || document.documentElement).appendChild(meta);
      }
      if (meta.getAttribute('content') !== content) {
        meta.setAttribute('content', content);
      }
    }
    apply();
    var obs = new MutationObserver(apply);
    obs.observe(document, { childList: true, subtree: true, attributes: true });
    document.addEventListener('DOMContentLoaded', function() {
      apply();
      obs.disconnect();
      ${MENU_STYLE_JS}
    });
  })();
  true;
`;

// Android WebView has issues with the viewport meta tag, so we need to inject it after the page has loaded
const ANDROID_VIEWPORT_JS = `
  var meta = document.querySelector('meta[name="viewport"]');
  if (!meta) {
    meta = document.createElement('meta');
    meta.setAttribute('name', 'viewport');
    document.getElementsByTagName('head')[0].appendChild(meta);
  }
  meta.setAttribute('content', 'width=762, shrink-to-fit=yes, user-scalable=yes');
  ${MENU_STYLE_JS}
`;

type InjectedScripts = {
  injectedJavaScript: string;
  injectedJavaScriptBeforeContentLoaded?: string;
};

/** Platform-specific scripts that set the viewport and restyle the menu page. */
export const getMenuScripts = (): InjectedScripts =>
  Platform.select({
    ios: {
      injectedJavaScriptBeforeContentLoaded: VIEWPORT_JS,
      injectedJavaScript: "true;",
    },
    android: {
      injectedJavaScript: `${ANDROID_VIEWPORT_JS}\n  true;`,
    },
    default: { injectedJavaScript: "true;" },
  });

// Injected JavaScript to hide the stwno.de page chrome on the opening hours page
export const HOURS_STYLE_JS = `
  var meta = document.querySelector('meta[name="viewport"]');
  if (!meta) {
    meta = document.createElement('meta');
    meta.setAttribute('name', 'viewport');
    document.getElementsByTagName('head')[0].appendChild(meta);
  }

  var style = document.createElement('style');
  style.innerHTML = \`
    .sketchwrap_top { display: none !important; }
    .content_main_left {display: none !important;}
    .top_menu {display: none !important;}
    main .content_main { padding-top:18px;}\`;
  document.getElementsByTagName('head')[0].appendChild(style);
  true;
`;
