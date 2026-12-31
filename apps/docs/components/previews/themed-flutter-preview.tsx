'use client';

import { FlutterPreview, type FlutterPreviewProps } from './flutter-preview';
import { useSiteTheme } from '@/lib/site-theme';

export function ThemedFlutterPreview(props: Omit<FlutterPreviewProps, 'style' | 'brightness'>) {
  const { style, brightness } = useSiteTheme();
  return <FlutterPreview {...props} style={style} brightness={brightness} />;
}
