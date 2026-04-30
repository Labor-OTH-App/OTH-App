// OTH News via official RSS 2.0 feed
// Feed: https://www.oth-regensburg.de/news.rss

import AsyncStorage from '@react-native-async-storage/async-storage';
import { useCallback, useEffect, useRef, useState } from 'react';

export const NEWS_RSS_URL = 'https://www.oth-regensburg.de/news.rss';

export interface NewsItem {
  guid: string;
  title: string;
  link: string;
  description: string;
  pubDate: string; // ISO string
  pubDateFormatted: string; // human-readable
}

export type NewsResult =
  | { type: 'items'; items: NewsItem[] }
  | { type: 'error' };

const CACHE_TTL_MS = 10 * 60 * 1000; // 10 minutes
const STORAGE_KEY = 'news_last_known';

const LOG_PREFIX = '[News]';
const DEBUG = __DEV__;
function log(...args: unknown[]) { if (DEBUG) console.log(LOG_PREFIX, ...args); }
function logError(...args: unknown[]) { console.error(LOG_PREFIX, ...args); }

let cache: { data: NewsResult; ts: number } | null = null;

function extractTag(xml: string, tag: string): string {
  // Handles both plain and CDATA content
  const re = new RegExp(`<${tag}[^>]*>(?:<!\\[CDATA\\[)?(.*?)(?:\\]\\]>)?</${tag}>`, 'si');
  const m = xml.match(re);
  return m ? m[1].trim() : '';
}

function parseRssItems(xml: string): NewsItem[] {
  const itemRegex = /<item>([\s\S]*?)<\/item>/gi;
  const items: NewsItem[] = [];
  let match: RegExpExecArray | null;

  while ((match = itemRegex.exec(xml)) !== null) {
    const block = match[1];
    const title = extractTag(block, 'title');
    const link = extractTag(block, 'link');
    const description = extractTag(block, 'description');
    const pubDateRaw = extractTag(block, 'pubDate');
    const guid = extractTag(block, 'guid');

    if (!title || !link) continue;

    let pubDate = '';
    let pubDateFormatted = '';
    try {
      const d = new Date(pubDateRaw);
      pubDate = d.toISOString();
      pubDateFormatted = d.toLocaleDateString('de-DE', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
      });
    } catch {}

    // Strip HTML tags from description
    const cleanDesc = description.replace(/<[^>]+>/g, '').trim();

    items.push({ guid: guid || link, title, link, description: cleanDesc, pubDate, pubDateFormatted });
    if (items.length >= 5) break;
  }
  return items;
}

async function fetchNews(): Promise<NewsResult> {
  if (cache && Date.now() - cache.ts < CACHE_TTL_MS) {
    log('Cache hit');
    return cache.data;
  }

  log(`Fetching RSS feed: ${NEWS_RSS_URL}`);
  const start = Date.now();

  try {
    const res = await fetch(NEWS_RSS_URL, {
      headers: { Accept: 'application/rss+xml, application/xml, text/xml' },
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const xml = await res.text();
    const items = parseRssItems(xml);
    if (items.length === 0) throw new Error('No items parsed');

    const result: NewsResult = { type: 'items', items };
    cache = { data: result, ts: Date.now() };
    log(`Fetched ${items.length} news items (${Date.now() - start}ms)`);
    await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(result));
    return result;
  } catch (e) {
    logError('Fetch failed:', e);
    try {
      const stored = await AsyncStorage.getItem(STORAGE_KEY);
      if (stored) {
        log('Using cached AsyncStorage fallback');
        return JSON.parse(stored) as NewsResult;
      }
    } catch {}
    return { type: 'error' };
  }
}

export function useNewsData() {
  const [data, setData] = useState<NewsResult | null>(null);
  const [loading, setLoading] = useState(true);
  const mountedRef = useRef(true);

  const refresh = useCallback(async () => {
    if (!mountedRef.current) return;
    setLoading(true);
    const result = await fetchNews();
    if (mountedRef.current) {
      setData(result);
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    mountedRef.current = true;
    refresh();
    return () => { mountedRef.current = false; };
  }, [refresh]);

  return { data, loading, refresh };
}
