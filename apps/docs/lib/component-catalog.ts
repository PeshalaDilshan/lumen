export type ComponentCategory = 'Actions' | 'Forms' | 'Surfaces';

export type ComponentEntry = {
  slug: string;
  name: string;
  category: ComponentCategory;
  description: string;
  previewId: string;
  previewLabel: string;
  dart: string;
};

export const componentCatalog: ComponentEntry[] = [
  {
    slug: 'button',
    name: 'Button',
    category: 'Actions',
    description: 'A button for actions, with variants for primary, secondary, outline, and quiet emphasis.',
    previewId: 'button',
    previewLabel: 'Interactive Lumen button preview',
    dart: "LumenButton(\n  onPressed: () {},\n  child: const Text('Get started'),\n)",
  },
  {
    slug: 'card',
    name: 'Card',
    category: 'Surfaces',
    description: 'A flexible surface for grouping related content and actions.',
    previewId: 'card',
    previewLabel: 'Lumen card preview',
    dart: "LumenCard(\n  child: const Padding(\n    padding: EdgeInsets.all(20),\n    child: Text('Project Atlas'),\n  ),\n)",
  },
  {
    slug: 'switch',
    name: 'Switch',
    category: 'Forms',
    description: 'A labeled, accessible control for turning a setting on or off.',
    previewId: 'toggle',
    previewLabel: 'Interactive Lumen switch preview',
    dart: "LumenSwitch(\n  value: enabled,\n  onChanged: (value) => setState(() => enabled = value),\n  label: const Text('Notifications'),\n)",
  },
];

export const componentBySlug = new Map(componentCatalog.map((entry) => [entry.slug, entry]));

export function validateComponentCatalog(
  entries: readonly ComponentEntry[] = componentCatalog,
  previews: readonly string[] = ['button', 'card', 'toggle'],
): string[] {
  const errors: string[] = [];
  const slugs = new Set<string>();
  for (const entry of entries) {
    if (slugs.has(entry.slug)) errors.push(`Duplicate component slug: ${entry.slug}`);
    slugs.add(entry.slug);
    if (!entry.name.trim() || !entry.description.trim() || !entry.dart.trim()) {
      errors.push(`Incomplete component catalog entry: ${entry.slug}`);
    }
    if (!['Actions', 'Forms', 'Surfaces'].includes(entry.category)) {
      errors.push(`Invalid category for ${entry.slug}`);
    }
    if (!previews.includes(entry.previewId)) errors.push(`Unknown preview ID for ${entry.slug}: ${entry.previewId}`);
  }
  return errors;
}
