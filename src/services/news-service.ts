// OTH News via official RSS 2.0 feed
// Feed: https://www.oth-regensburg.de/news.rss

import { useQuery } from "@tanstack/react-query";

export const NEWS_RSS_URL = "https://www.oth-regensburg.de/news.rss";

export type NewsItem = {
  guid: string;
  title: string;
  link: string;
  description: string;
  pubDate: string; // ISO string
  pubDateFormatted: string; // human-readable
};

export type NewsResult =
  { type: "items"; items: NewsItem[] } | { type: "error" };

const STALE_TIME_MS = 10 * 60 * 1000; // 10 minutes

const LOG_PREFIX = "[News]";
const DEBUG = __DEV__;
function log(...args: unknown[]) {
  if (DEBUG) {
    console.log(LOG_PREFIX, ...args);
  }
}
function logError(...args: unknown[]) {
  console.error(LOG_PREFIX, ...args);
}

function extractTag(xml: string, tag: string): string {
  // Handles both plain and CDATA content
  const re = new RegExp(
    `<${tag}[^>]*>(?:<!\\[CDATA\\[)?(.*?)(?:\\]\\]>)?</${tag}>`,
    "si",
  );
  const m = xml.match(re);
  return m?.[1]?.trim() ?? "";
}

function parseRssItems(xml: string): NewsItem[] {
  const itemRegex = /<item>([\s\S]*?)<\/item>/gi;
  const items: NewsItem[] = [];
  let match: RegExpExecArray | null;

  while ((match = itemRegex.exec(xml)) !== null) {
    const block = match[1] ?? "";
    const title = extractTag(block, "title");
    const link = extractTag(block, "link");
    const description = extractTag(block, "description");
    const pubDateRaw = extractTag(block, "pubDate");
    const guid = extractTag(block, "guid");

    if (!title || !link) {
      continue;
    }

    let pubDate = "";
    let pubDateFormatted = "";
    try {
      const d = new Date(pubDateRaw);
      pubDate = d.toISOString();
      pubDateFormatted = d.toLocaleDateString("de-DE", {
        day: "2-digit",
        month: "2-digit",
        year: "numeric",
      });
    } catch {}

    // Strip HTML tags from description
    const cleanDesc = description.replace(/<[^>]+>/g, "").trim();

    items.push({
      guid: guid || link,
      title,
      link,
      description: cleanDesc,
      pubDate,
      pubDateFormatted,
    });
    if (items.length >= 5) {
      break;
    }
  }
  return items;
}

async function fetchNews(): Promise<Exclude<NewsResult, { type: "error" }>> {
  log(`Fetching RSS feed: ${NEWS_RSS_URL}`);
  const start = Date.now();

  const res = await fetch(NEWS_RSS_URL, {
    headers: { Accept: "application/rss+xml, application/xml, text/xml" },
  });
  if (!res.ok) {
    throw new Error(`HTTP ${res.status}`);
  }
  const xml = await res.text();
  const items = parseRssItems(xml);
  if (items.length === 0) {
    throw new Error("No items parsed");
  }

  log(`Fetched ${items.length} news items (${Date.now() - start}ms)`);
  return { type: "items", items };
}

export function useNewsData() {
  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ["news"],
    queryFn: fetchNews,
    staleTime: STALE_TIME_MS,
  });

  if (isError) {
    logError("Query error");
  }

  return {
    data: isError ? ({ type: "error" } as NewsResult) : (data ?? null),
    loading: isLoading,
    refresh: refetch,
  };
}
