import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  runApp(
    LumenApp(
      theme: LumenThemeData.light(),
      darkTheme: LumenThemeData.dark(),
      home: const LumenGalleryApp(),
    ),
  );
}

class LumenGalleryApp extends StatefulWidget {
  const LumenGalleryApp({super.key});

  @override
  State<LumenGalleryApp> createState() => _LumenGalleryAppState();
}

class _LumenGalleryAppState extends State<LumenGalleryApp> {
  LumenStyle _style = LumenStyle.lumen;
  bool _dark = false;
  bool _installCommandCopied = false;

  Future<void> _copyInstallCommand() async {
    await Clipboard.setData(
      const ClipboardData(text: 'flutter pub add lumen_flutter'),
    );
    if (!mounted) return;
    setState(() => _installCommandCopied = true);
  }
  bool _checked = true;
  String? _selectedPlan = 'Starter';
  DateTime? _selectedDate = DateTime.now();
  int _page = 3;
  double _splitRatio = 0.32;
  int? _tableSortColumn;
  bool _tableSortAscending = true;
  Set<int> _selectedTableRows = <int>{};
  int _tablePage = 1;

  @override
  Widget build(BuildContext context) {
    final theme = LumenThemeData.fromStyle(
      style: _style,
      brightness: _dark ? LumenBrightness.dark : LumenBrightness.light,
    );

    return LumenTheme(
      data: theme,
      child: Builder(
        builder: (context) {
          final colors = theme.colors;
          return ColoredBox(
            color: colors.background,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    children: [
                      _GalleryHeader(
                        style: _style,
                        dark: _dark,
                        onStyleChanged: (style) {
                          if (style != null) setState(() => _style = style);
                        },
                        onBrightnessChanged: (value) =>
                            setState(() => _dark = value),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(theme.spacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _GalleryHero(
                                theme: theme,
                                copied: _installCommandCopied,
                                onCopyInstallCommand: _copyInstallCommand,
                              ),
                              SizedBox(height: theme.spacing.xl),
                              _Section(
                                title: 'Actions and feedback',
                                description:
                                    'Buttons, badges and content surfaces.',
                                child: Wrap(
                                  spacing: theme.spacing.sm,
                                  runSpacing: theme.spacing.sm,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    LumenButton(
                                      onPressed: () {},
                                      child: const Text('Primary action'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.secondary,
                                      onPressed: () {},
                                      child: const Text('Secondary'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.outline,
                                      onPressed: () {},
                                      child: const Text('Outline'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.ghost,
                                      onPressed: () {},
                                      child: const Text('Ghost'),
                                    ),
                                    const LumenBadge(
                                      variant: LumenBadgeVariant.primary,
                                      child: Text('New'),
                                    ),
                                    const LumenBadge(
                                      variant: LumenBadgeVariant.outline,
                                      child: Text('Preview'),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              const _Section(
                                title: 'Notifications',
                                description:
                                    'Accessible toast surfaces and caller-managed stacking.',
                                child: SizedBox(
                                  height: 180,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      LumenToastRegion(
                                        toasts: [
                                          LumenToast(
                                            title: Text('Changes saved'),
                                            description: Text(
                                              'Your settings are up to date.',
                                            ),
                                            leading: Text('✓'),
                                            liveRegion: false,
                                          ),
                                          LumenToast(
                                            title: Text(
                                              'Connection interrupted',
                                            ),
                                            description: Text(
                                              'Some changes may not have synced.',
                                            ),
                                            variant:
                                                LumenToastVariant.destructive,
                                            liveRegion: false,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Feedback and status',
                                description:
                                    'Contextual callouts and progress feedback.',
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const LumenAlert(
                                      title: Text('Profile updated'),
                                      description: Text(
                                        'Your changes have been saved successfully.',
                                      ),
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    const LumenAlert(
                                      variant: LumenAlertVariant.destructive,
                                      title: Text('Unable to sync'),
                                      description: Text(
                                        'Check your connection and try again.',
                                      ),
                                      liveRegion: true,
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    const LumenProgress(
                                      value: 0.68,
                                      semanticLabel: 'Upload progress',
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Form controls',
                                description: 'Text input, selection and state.',
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const LumenTextField(
                                      label: 'Display name',
                                      placeholder: 'Enter your name',
                                      helperText:
                                          'This is visible on your profile.',
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    LumenSelect<String>(
                                      value: _selectedPlan,
                                      placeholder: 'Choose a plan',
                                      options: const [
                                        LumenSelectOption(
                                          value: 'Starter',
                                          label: 'Starter',
                                        ),
                                        LumenSelectOption(
                                          value: 'Pro',
                                          label: 'Pro',
                                        ),
                                        LumenSelectOption(
                                          value: 'Enterprise',
                                          label: 'Enterprise',
                                        ),
                                      ],
                                      onChanged: (value) =>
                                          setState(() => _selectedPlan = value),
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    LumenCheckbox(
                                      value: _checked,
                                      onChanged: (value) => setState(
                                        () => _checked = value ?? false,
                                      ),
                                      label: const Text(
                                        'Accept the example terms',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Input groups',
                                description:
                                    'Shared input surfaces with composable addons.',
                                child: LumenInputGroup(
                                  leading: const LumenInputGroupAddon(
                                    child: Text('https://'),
                                  ),
                                  trailing: const LumenInputGroupAddon(
                                    child: Text('.com'),
                                  ),
                                  header: Text(
                                    'Website',
                                    style: theme.typography.label.copyWith(
                                      color: theme.colors.mutedForeground,
                                    ),
                                  ),
                                  child: const LumenTextField(
                                    label: 'Website address',
                                    showLabel: false,
                                    showDecoration: false,
                                    placeholder: 'example',
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Button groups',
                                description:
                                    'Related actions with responsive wrapping.',
                                child: LumenButtonGroup(
                                  semanticLabel: 'Document actions',
                                  children: [
                                    LumenButton(
                                      onPressed: () {},
                                      child: const Text('Save'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.outline,
                                      onPressed: () {},
                                      child: const Text('Preview'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.ghost,
                                      onPressed: () {},
                                      child: const Text('Share'),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              const _Section(
                                title: 'Field composition',
                                description:
                                    'Composable labels, descriptions and validation.',
                                child: LumenFieldGroup(
                                  children: [
                                    LumenField(
                                      label: Text('Email address'),
                                      description: Text(
                                        'Used for account notifications.',
                                      ),
                                      isRequired: true,
                                      child: LumenTextField(
                                        label: 'Email address',
                                        showLabel: false,
                                        placeholder: 'you@example.com',
                                      ),
                                    ),
                                    LumenField(
                                      label: Text('Display name'),
                                      orientation:
                                          LumenFieldOrientation.responsive,
                                      error: Text(
                                        'Choose a name with at least 3 characters.',
                                      ),
                                      child: LumenTextField(
                                        label: 'Display name',
                                        showLabel: false,
                                        placeholder: 'Your name',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Tabs',
                                description: 'Switch between related views.',
                                child: LumenTabs(
                                  tabs: [
                                    LumenTabItem(
                                      label: const Text('Overview'),
                                      content: Text(
                                        'Overview content stays mounted while '
                                        'you explore other tabs.',
                                        style: theme.typography.body.copyWith(
                                          color: colors.mutedForeground,
                                        ),
                                      ),
                                    ),
                                    LumenTabItem(
                                      label: const Text('Activity'),
                                      content: Text(
                                        'Recent activity and updates appear here.',
                                        style: theme.typography.body.copyWith(
                                          color: colors.mutedForeground,
                                        ),
                                      ),
                                    ),
                                    const LumenTabItem(
                                      label: Text('Disabled'),
                                      content: Text('Unavailable'),
                                      enabled: false,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              const _Section(
                                title: 'Accordion',
                                description:
                                    'Progressively disclose supporting information.',
                                child: LumenAccordion(
                                  items: [
                                    LumenAccordionItem(
                                      title: Text('What is Lumen?'),
                                      content: Text(
                                        'A Flutter UI library with its own design '
                                        'tokens, theme engine and component APIs.',
                                      ),
                                      initiallyExpanded: true,
                                    ),
                                    LumenAccordionItem(
                                      title: Text('Does it require Material?'),
                                      content: Text(
                                        'No. Core components are built with Flutter '
                                        'widgets and lower-level primitives.',
                                      ),
                                    ),
                                    LumenAccordionItem(
                                      title: Text('Can I customize the style?'),
                                      content: Text(
                                        'Yes. Choose one of the built-in styles or '
                                        'provide a custom color scheme.',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Calendar',
                                description:
                                    'Select a date with optional constraints.',
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: LumenCalendar(
                                    selectedDate: _selectedDate,
                                    minimumDate: DateTime(2020),
                                    maximumDate: DateTime(2035),
                                    onChanged: (date) =>
                                        setState(() => _selectedDate = date),
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Table',
                                description:
                                    'Structured content with optional row interactions.',
                                child: LumenTable(
                                  columns: const [
                                    LumenTableColumn(
                                      label: Text('Component'),
                                      sortable: true,
                                    ),
                                    LumenTableColumn(
                                      label: Text('Status'),
                                      sortable: true,
                                    ),
                                    LumenTableColumn(
                                      label: Text('Version'),
                                      numeric: true,
                                      width: 100,
                                      sortable: true,
                                    ),
                                  ],
                                  rows: const [
                                    [
                                      Text('Tabs'),
                                      LumenBadge(
                                        variant: LumenBadgeVariant.primary,
                                        child: Text('Available'),
                                      ),
                                      Text('0.1'),
                                    ],
                                    [
                                      Text('Accordion'),
                                      LumenBadge(
                                        variant: LumenBadgeVariant.primary,
                                        child: Text('Available'),
                                      ),
                                      Text('0.1'),
                                    ],
                                    [
                                      Text('Calendar'),
                                      LumenBadge(
                                        variant: LumenBadgeVariant.primary,
                                        child: Text('Available'),
                                      ),
                                      Text('0.1'),
                                    ],
                                    [
                                      Text('Menubar'),
                                      LumenBadge(
                                        variant: LumenBadgeVariant.primary,
                                        child: Text('Available'),
                                      ),
                                      Text('0.1'),
                                    ],
                                  ],
                                  sortColumnIndex: _tableSortColumn,
                                  sortAscending: _tableSortAscending,
                                  onSort: (sort) {
                                    setState(() {
                                      _tableSortColumn = sort.columnIndex;
                                      _tableSortAscending = sort.ascending;
                                    });
                                  },
                                  selectedRows: _selectedTableRows,
                                  onSelectionChanged: (value) => setState(
                                    () => _selectedTableRows = value,
                                  ),
                                  page: _tablePage,
                                  rowsPerPage: 3,
                                  onPageChanged: (value) =>
                                      setState(() => _tablePage = value),
                                  alternatingRows: true,
                                  onRowTap: (index) {},
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Resizable panels',
                                description:
                                    'Split a workspace and resize it with pointer or keyboard input.',
                                child: SizedBox(
                                  height: 164,
                                  child: LumenResizable(
                                    ratio: _splitRatio,
                                    onChanged: (value) =>
                                        setState(() => _splitRatio = value),
                                    minFirstExtent: 120,
                                    minSecondExtent: 160,
                                    first: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.muted,
                                        borderRadius: BorderRadius.circular(
                                          theme.radius.md,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Sidebar',
                                          style:
                                              theme.typography.label.copyWith(
                                            color: colors.foreground,
                                          ),
                                        ),
                                      ),
                                    ),
                                    second: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.surface,
                                        border: Border.all(
                                          color: colors.border,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          theme.radius.md,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Workspace',
                                          style:
                                              theme.typography.label.copyWith(
                                            color: colors.foreground,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Scroll area',
                                description:
                                    'Scroll finite content with a themed, draggable scrollbar.',
                                child: SizedBox(
                                  height: 156,
                                  child: LumenScrollArea(
                                    padding: const EdgeInsets.all(12),
                                    scrollbarVisibility:
                                        LumenScrollbarVisibility.always,
                                    showTrack: true,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (var index = 1;
                                            index <= 12;
                                            index++)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 7,
                                            ),
                                            child: Text(
                                              'Scrollable item $index',
                                              style: theme.typography.body
                                                  .copyWith(
                                                color: colors.foreground,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Navigation',
                                description:
                                    'Hierarchical location and controlled page navigation.',
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    LumenBreadcrumb(
                                      items: [
                                        LumenBreadcrumbItem(
                                          label: const Text('Workspace'),
                                          onPressed: () {},
                                        ),
                                        LumenBreadcrumbItem(
                                          label: const Text('Design system'),
                                          onPressed: () {},
                                        ),
                                        const LumenBreadcrumbItem(
                                          label: Text('Components'),
                                          current: true,
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    LumenNavigationMenu(
                                      items: [
                                        LumenNavigationMenuItem(
                                          label: const Text('Overview'),
                                          selected: true,
                                          onPressed: () {},
                                        ),
                                        LumenNavigationMenuItem(
                                          label: const Text('Projects'),
                                          onPressed: () {},
                                        ),
                                        LumenNavigationMenuItem(
                                          label: const Text('Settings'),
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    LumenMenubar(
                                      menus: [
                                        LumenMenubarMenu(
                                          label: const Text('File'),
                                          items: [
                                            LumenMenubarItem(
                                              label: const Text('New project'),
                                              shortcut: const Text('Ctrl+N'),
                                              onSelected: () {},
                                            ),
                                            LumenMenubarItem(
                                              label: const Text(
                                                'Delete project',
                                              ),
                                              destructive: true,
                                              onSelected: () {},
                                            ),
                                          ],
                                        ),
                                        LumenMenubarMenu(
                                          label: const Text('Edit'),
                                          items: [
                                            LumenMenubarItem(
                                              label: const Text('Undo'),
                                              onSelected: () {},
                                            ),
                                            LumenMenubarItem(
                                              label: const Text('Redo'),
                                              onSelected: () {},
                                            ),
                                          ],
                                        ),
                                        LumenMenubarMenu(
                                          label: const Text('View'),
                                          items: [
                                            LumenMenubarItem(
                                              label: const Text('Appearance'),
                                              onSelected: () {},
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: theme.spacing.md),
                                    LumenPagination(
                                      page: _page,
                                      pageCount: 24,
                                      showFirstLast: true,
                                      onPageChanged: (page) =>
                                          setState(() => _page = page),
                                    ),
                                    SizedBox(height: theme.spacing.xs),
                                    Text(
                                      'Page $_page of 24',
                                      textAlign: TextAlign.center,
                                      style: theme.typography.label.copyWith(
                                        color: colors.mutedForeground,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Context menu',
                                description:
                                    'Secondary-click, long-press, or keyboard-triggered actions.',
                                child: LumenContextMenu(
                                  items: [
                                    LumenContextMenuItem(
                                      label: const Text('Rename item'),
                                      leading: const Text('✎'),
                                      onSelected: () {},
                                    ),
                                    LumenContextMenuItem(
                                      label: const Text('Duplicate item'),
                                      leading: const Text('▣'),
                                      onSelected: () {},
                                    ),
                                    LumenContextMenuItem(
                                      label: const Text('Delete item'),
                                      destructive: true,
                                      onSelected: () {},
                                    ),
                                  ],
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.muted,
                                      borderRadius: BorderRadius.circular(
                                        theme.radius.md,
                                      ),
                                      border: Border.all(color: colors.border),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(theme.spacing.lg),
                                      child: const Text(
                                        'Right-click or long-press this surface',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Command palette',
                                description:
                                    'Search grouped actions with keyboard navigation.',
                                child: LumenCommand(
                                  autofocus: false,
                                  groups: [
                                    LumenCommandGroup(
                                      heading: 'Workspace',
                                      items: [
                                        LumenCommandItem(
                                          label: 'Create project',
                                          keywords: ['new', 'workspace'],
                                          shortcut: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              LumenKbd(label: '⌘'),
                                              SizedBox(width: 4),
                                              LumenKbd(label: 'N'),
                                            ],
                                          ),
                                          onSelected: () {},
                                        ),
                                        LumenCommandItem(
                                          label: 'Open settings',
                                          keywords: [
                                            'preferences',
                                            'configuration',
                                          ],
                                          onSelected: () {},
                                        ),
                                      ],
                                    ),
                                    LumenCommandGroup(
                                      heading: 'Navigation',
                                      items: [
                                        LumenCommandItem(
                                          label: 'Go to components',
                                          keywords: ['browse', 'library'],
                                          onSelected: () {},
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.lg),
                              _Section(
                                title: 'Overlays',
                                description:
                                    'Modal and anchored interaction patterns.',
                                child: Wrap(
                                  spacing: theme.spacing.sm,
                                  runSpacing: theme.spacing.sm,
                                  children: [
                                    LumenButton(
                                      variant: LumenButtonVariant.outline,
                                      onPressed: () {
                                        LumenDialog.show<void>(
                                          context: context,
                                          builder: (dialogContext) =>
                                              LumenDialog(
                                            title: const Text(
                                              'Confirm action',
                                            ),
                                            description: const Text(
                                              'This dialog is rendered with the Lumen overlay surface.',
                                            ),
                                            actions: [
                                              LumenButton(
                                                variant:
                                                    LumenButtonVariant.ghost,
                                                onPressed: () => Navigator.of(
                                                  dialogContext,
                                                ).pop(),
                                                child: const Text('Cancel'),
                                              ),
                                              LumenButton(
                                                onPressed: () => Navigator.of(
                                                  dialogContext,
                                                ).pop(),
                                                child: const Text(
                                                  'Continue',
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text('Open dialog'),
                                    ),
                                    LumenButton(
                                      variant: LumenButtonVariant.outline,
                                      onPressed: () {
                                        LumenSheet.show<void>(
                                          context: context,
                                          builder: (_) => const LumenSheet(
                                            title: Text('Quick settings'),
                                            child: Text(
                                              'A responsive surface for secondary tasks.',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Open sheet'),
                                    ),
                                    const LumenTooltip(
                                      message: 'A short contextual hint',
                                      child: Text('Hover or focus for tooltip'),
                                    ),
                                    LumenHoverCard(
                                      trigger: const Text(
                                        'Hover for project preview',
                                      ),
                                      content: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Project Atlas',
                                            style:
                                                theme.typography.title.copyWith(
                                              color: colors.foreground,
                                            ),
                                          ),
                                          SizedBox(height: theme.spacing.xs),
                                          Text(
                                            'A collaborative workspace for product teams.',
                                            style:
                                                theme.typography.body.copyWith(
                                              color: colors.mutedForeground,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    LumenPopover(
                                      trigger: const Text('Open popover'),
                                      content: Padding(
                                        padding: EdgeInsets.all(
                                          theme.spacing.sm,
                                        ),
                                        child: const Text(
                                          'Anchored content panel',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: theme.spacing.xl),
                              Text(
                                'Lumen • Early development',
                                textAlign: TextAlign.center,
                                style: theme.typography.label.copyWith(
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryHero extends StatelessWidget {
  const _GalleryHero({
    required this.theme,
    required this.copied,
    required this.onCopyInstallCommand,
  });

  final LumenThemeData theme;
  final bool copied;
  final VoidCallback onCopyInstallCommand;

  @override
  Widget build(BuildContext context) {
    final colors = theme.colors;

    return Container(
      padding: EdgeInsets.all(theme.spacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(theme.radius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LumenBadge(
            variant: LumenBadgeVariant.primary,
            child: Text('FLUTTER-NATIVE DESIGN SYSTEM'),
          ),
          SizedBox(height: theme.spacing.md),
          Text(
            'Build with clarity.',
            style: theme.typography.display.copyWith(
              color: colors.foreground,
            ),
          ),
          SizedBox(height: theme.spacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              'A cohesive set of accessible, composable Flutter components. '
              'Bring your interface together with seven built-in styles, '
              'light and dark themes, and no Material or Cupertino dependency.',
              style: theme.typography.body.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ),
          SizedBox(height: theme.spacing.xl),
          Container(
            padding: EdgeInsets.all(theme.spacing.md),
            decoration: BoxDecoration(
              color: colors.muted,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(theme.radius.md),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: theme.spacing.md,
              runSpacing: theme.spacing.sm,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'GET STARTED',
                      style: theme.typography.label.copyWith(
                        color: colors.mutedForeground,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: theme.spacing.xs),
                    Text(
                      'flutter pub add lumen_flutter',
                      style: theme.typography.body.copyWith(
                        color: colors.foreground,
                      ),
                    ),
                  ],
                ),
                LumenButton(
                  variant: LumenButtonVariant.outline,
                  onPressed: onCopyInstallCommand,
                  child: Text(copied ? 'Copied' : 'Copy command'),
                ),
              ],
            ),
          ),
          SizedBox(height: theme.spacing.md),
          Text(
            '7 styles  •  Light and dark themes  •  200+ public API declarations',
            style: theme.typography.label.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader({
    required this.style,
    required this.dark,
    required this.onStyleChanged,
    required this.onBrightnessChanged,
  });

  final LumenStyle style;
  final bool dark;
  final ValueChanged<LumenStyle?> onStyleChanged;
  final ValueChanged<bool> onBrightnessChanged;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      padding: EdgeInsets.all(theme.spacing.md),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: theme.spacing.md,
        runSpacing: theme.spacing.sm,
        children: [
          Text(
            'LUMEN',
            style: theme.typography.title.copyWith(
              color: theme.colors.foreground,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(
            width: 150,
            child: LumenSelect<LumenStyle>(
              value: style,
              options: const [
                LumenSelectOption(value: LumenStyle.lumen, label: 'Lumen'),
                LumenSelectOption(value: LumenStyle.slate, label: 'Slate'),
                LumenSelectOption(value: LumenStyle.mist, label: 'Mist'),
                LumenSelectOption(value: LumenStyle.ember, label: 'Ember'),
                LumenSelectOption(value: LumenStyle.sage, label: 'Sage'),
                LumenSelectOption(value: LumenStyle.mono, label: 'Mono'),
                LumenSelectOption(value: LumenStyle.aurora, label: 'Aurora'),
              ],
              onChanged: onStyleChanged,
            ),
          ),
          LumenButton(
            variant: LumenButtonVariant.ghost,
            onPressed: () => onBrightnessChanged(!dark),
            child: Text(dark ? 'Light' : 'Dark'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      padding: EdgeInsets.all(theme.spacing.lg),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(theme.radius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.typography.title.copyWith(
              color: theme.colors.foreground,
            ),
          ),
          SizedBox(height: theme.spacing.xs),
          Text(
            description,
            style: theme.typography.body.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          SizedBox(height: theme.spacing.lg),
          child,
        ],
      ),
    );
  }
}
