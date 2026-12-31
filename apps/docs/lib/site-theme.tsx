'use client';

import { createContext, useContext, useEffect, useMemo, useSyncExternalStore, type ReactNode } from 'react';

import { getPreviewManager } from '@/components/previews/flutter-runtime';
import type { LumenStyle, PreviewBrightness } from '@/components/previews/preview-types';

type SiteTheme = { style: LumenStyle; brightness: PreviewBrightness };
type SiteThemeContextValue = SiteTheme & {
  setStyle: (style: LumenStyle) => void;
  toggleBrightness: () => void;
};

const ThemeContext = createContext<SiteThemeContextValue | null>(null);
const STORAGE_KEY = 'lumen-site-theme';
const DEFAULT_THEME: SiteTheme = { style: 'lumen', brightness: 'dark' };
const listeners = new Set<() => void>();

function isSiteTheme(value: unknown): value is SiteTheme {
  if (!value || typeof value !== 'object') return false;
  const theme = value as Record<string, unknown>;
  return ['lumen', 'slate', 'mist', 'ember', 'sage', 'mono', 'aurora'].includes(theme.style as string) && ['light', 'dark'].includes(theme.brightness as string);
}

function readInitialTheme(): SiteTheme {
  if (typeof window === 'undefined') return DEFAULT_THEME;
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    const parsed: unknown = stored ? JSON.parse(stored) : null;
    return isSiteTheme(parsed) ? parsed : DEFAULT_THEME;
  } catch {
    localStorage.removeItem(STORAGE_KEY);
    return DEFAULT_THEME;
  }
}

let currentTheme = readInitialTheme();

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

function getSnapshot() {
  return currentTheme;
}

function updateTheme(update: (theme: SiteTheme) => SiteTheme) {
  currentTheme = update(currentTheme);
  localStorage.setItem(STORAGE_KEY, JSON.stringify(currentTheme));
  listeners.forEach((listener) => listener());
}

export function SiteThemeProvider({ children }: { children: ReactNode }) {
  const theme = useSyncExternalStore(subscribe, getSnapshot, () => DEFAULT_THEME);

  useEffect(() => {
    document.documentElement.dataset.style = theme.style;
    document.documentElement.dataset.brightness = theme.brightness;
    document.documentElement.classList.toggle('dark', theme.brightness === 'dark');
    localStorage.setItem(STORAGE_KEY, JSON.stringify(theme));
    getPreviewManager().updateTheme(theme.style, theme.brightness);
  }, [theme]);

  const value = useMemo<SiteThemeContextValue>(() => ({
    ...theme,
    setStyle: (style) => updateTheme((current) => ({ ...current, style })),
    toggleBrightness: () => updateTheme((current) => ({ ...current, brightness: current.brightness === 'dark' ? 'light' : 'dark' })),
  }), [theme]);

  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}

export function useSiteTheme() {
  const value = useContext(ThemeContext);
  if (!value) throw new Error('useSiteTheme must be used inside SiteThemeProvider.');
  return value;
}
