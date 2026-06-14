import * as WebBrowser from "expo-web-browser";

const DOCUMENT_EXTENSIONS = new Set([
  ".pdf",
  ".doc",
  ".docx",
  ".ppt",
  ".pptx",
  ".xls",
  ".xlsx",
  ".csv",
  ".ics",
  ".rtf",
  ".txt",
  ".zip",
]);

export function shouldOpenInSystemBrowser(url: string): boolean {
  try {
    const { pathname } = new URL(url);
    const normalizedPathname = pathname.toLowerCase();

    for (const extension of DOCUMENT_EXTENSIONS) {
      if (normalizedPathname.endsWith(extension)) {
        return true;
      }
    }

    return false;
  } catch {
    return false;
  }
}

export async function openUrlWithSystemBrowser(url: string) {
  await WebBrowser.openBrowserAsync(url);
}

export function shouldAllowWebViewNavigation(
  requestedUrl: string,
  initialUrl?: string | null,
): boolean {
  if (!requestedUrl || requestedUrl === initialUrl) {
    return true;
  }

  if (!shouldOpenInSystemBrowser(requestedUrl)) {
    return true;
  }

  void openUrlWithSystemBrowser(requestedUrl);
  return false;
}
