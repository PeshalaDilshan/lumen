import { AppSidebar } from '@/components/app-sidebar';

export function DocsSidebar({ activeSlug }: { activeSlug?: string }) {
  return <AppSidebar activeSlug={activeSlug} />;
}
