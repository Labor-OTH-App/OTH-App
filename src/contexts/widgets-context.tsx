import { DEFAULT_QUICK_LINKS, type QuickLink } from "@/constants/quick-links";
import AsyncStorage from "@react-native-async-storage/async-storage";
import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
} from "react";

export type WidgetId = "untis" | "mensa" | "bus" | "news" | "quicklinks";

export type HomeItem = {
  id: WidgetId;
  visible: boolean;
  order: number;
};

const STORAGE_KEY = "home_items_config";

const DEFAULT_ITEMS: HomeItem[] = [
  { id: "untis", visible: true, order: 0 },
  { id: "mensa", visible: true, order: 1 },
  { id: "bus", visible: true, order: 2 },
  { id: "news", visible: true, order: 3 },
  { id: "quicklinks", visible: true, order: 4 },
];

type WidgetsContextType = {
  items: HomeItem[];
  setVisible: (id: WidgetId, visible: boolean) => void;
  reorder: (newOrder: HomeItem[]) => void;
  visibleQuickLinks: QuickLink[];
  setQuickLinkVisible: (id: string, visible: boolean) => void;
  quickLinkConfig: Record<string, boolean>;
};

const WidgetsContext = createContext<WidgetsContextType | undefined>(undefined);

const QUICK_LINK_STORAGE_KEY = "home_quicklinks_config";

export function WidgetsProvider({ children }: { children: React.ReactNode }) {
  const [items, setItems] = useState<HomeItem[]>(DEFAULT_ITEMS);
  const [quickLinkConfig, setQuickLinkConfig] = useState<
    Record<string, boolean>
  >({});

  useEffect(() => {
    void (async () => {
      try {
        const [stored, qlStored] = await Promise.all([
          AsyncStorage.getItem(STORAGE_KEY),
          AsyncStorage.getItem(QUICK_LINK_STORAGE_KEY),
        ]);
        if (stored) {
          const parsed: HomeItem[] = JSON.parse(stored);
          // Merge with defaults to handle new items added in updates
          const merged = DEFAULT_ITEMS.map((def) => {
            const saved = parsed.find((p) => p.id === def.id);
            return saved ?? def;
          });
          // Sort by saved order
          merged.sort((a, b) => {
            const ai = parsed.findIndex((p) => p.id === a.id);
            const bi = parsed.findIndex((p) => p.id === b.id);
            return (ai === -1 ? 999 : ai) - (bi === -1 ? 999 : bi);
          });
          setItems(merged);
        }
        if (qlStored) {
          setQuickLinkConfig(JSON.parse(qlStored));
        }
      } catch {}
    })();
  }, []);

  const persist = useCallback(async (newItems: HomeItem[]) => {
    try {
      await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(newItems));
    } catch {}
  }, []);

  const setVisible = useCallback(
    (id: WidgetId, visible: boolean) => {
      setItems((prev) => {
        const next = prev.map((item) =>
          item.id === id ? { ...item, visible } : item,
        );
        void persist(next);
        return next;
      });
    },
    [persist],
  );

  const reorder = useCallback(
    (newOrder: HomeItem[]) => {
      const reindexed = newOrder.map((item, idx) => ({ ...item, order: idx }));
      setItems(reindexed);
      void persist(reindexed);
    },
    [persist],
  );

  const setQuickLinkVisible = useCallback((id: string, visible: boolean) => {
    setQuickLinkConfig((prev) => {
      const next = { ...prev, [id]: visible };
      AsyncStorage.setItem(QUICK_LINK_STORAGE_KEY, JSON.stringify(next)).catch(
        () => {},
      );
      return next;
    });
  }, []);

  const visibleQuickLinks = DEFAULT_QUICK_LINKS.filter(
    (ql) => quickLinkConfig[ql.id] !== false,
  );

  return (
    <WidgetsContext.Provider
      value={{
        items,
        setVisible,
        reorder,
        visibleQuickLinks,
        setQuickLinkVisible,
        quickLinkConfig,
      }}
    >
      {children}
    </WidgetsContext.Provider>
  );
}

export function useWidgets() {
  const ctx = useContext(WidgetsContext);
  if (!ctx) {
    throw new Error("useWidgets must be used within WidgetsProvider");
  }
  return ctx;
}
