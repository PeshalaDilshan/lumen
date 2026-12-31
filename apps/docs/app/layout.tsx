import type { Metadata } from 'next';
import './globals.css';
import { SiteHeader } from '@/components/layout/site-header';
import { SiteThemeProvider } from '@/lib/site-theme';
import { TooltipProvider } from '@/components/ui/tooltip';

export const metadata: Metadata = {
  title: { default: 'Lumen', template: '%s | Lumen' },
  description: 'A Flutter-native design system and component library.',
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body><TooltipProvider><SiteThemeProvider><SiteHeader />{children}</SiteThemeProvider></TooltipProvider></body>
    </html>
  );
}
