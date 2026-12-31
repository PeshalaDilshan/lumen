'use client';

import { useState } from 'react';

import { FlutterPreview } from '@/components/previews/flutter-preview';
import { Button } from '@/components/ui/button';
import { useSiteTheme } from '@/lib/site-theme';

export default function PreviewCheckPage() {
  const [showCard, setShowCard] = useState(true);
  const { style, brightness } = useSiteTheme();
  return <main className="preview-check-page"><p className="eyebrow">Flutter multi-view integration</p><h1>Preview lifecycle check</h1><p>These scenes share one Flutter web engine.</p><Button variant="outline" onClick={() => setShowCard(false)}>Unmount card preview</Button><div className="preview-check-grid"><FlutterPreview testId="button-preview" instanceId="check-button" previewId="button" style={style} brightness={brightness} label="Button scene" className="preview-check-card" />{showCard && <FlutterPreview testId="card-preview" instanceId="check-card" previewId="card" style={style} brightness={brightness} label="Card scene" className="preview-check-card" />}</div></main>;
}
