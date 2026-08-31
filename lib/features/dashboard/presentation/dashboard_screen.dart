import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../ai_assistant/presentation/screens/chat_screen.dart';
import '../../ai_assistant/presentation/screens/vision_screen.dart';

/// Whether a feature opens the text chat workspace or the vision scanner.
enum FeatureKind { chat, vision }

/// Immutable description of a single campus feature card.
class CampusFeature {
  const CampusFeature({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.kind,
    this.systemInstruction = '',
    this.hint = '',
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final FeatureKind kind;
  final String systemInstruction;
  final String hint;
}

const List<CampusFeature> _features = [
  CampusFeature(
    title: 'Campus Buddy',
    subtitle: 'General Q&A and brainstorming',
    icon: Icons.smart_toy_outlined,
    kind: FeatureKind.chat,
    systemInstruction:
        'You are Campus Buddy, a friendly and concise assistant for university '
        'students. Answer general questions clearly and encourage curiosity.',
    hint: 'Ask me anything about campus life or your studies…',
  ),
  CampusFeature(
    title: 'Smart Scanner',
    subtitle: 'Analyze diagrams, circuits & notes',
    icon: Icons.document_scanner_outlined,
    kind: FeatureKind.vision,
  ),
  CampusFeature(
    title: 'Code Helper',
    subtitle: 'Debug and explain code',
    icon: Icons.terminal_outlined,
    kind: FeatureKind.chat,
    systemInstruction:
        'You are Code Helper, a patient programming tutor. Explain code, find '
        'bugs, and show clean examples with short, focused snippets.',
    hint: 'Paste code or describe the bug you are stuck on…',
  ),
  CampusFeature(
    title: 'Essay Outline',
    subtitle: 'Structure essays & reports',
    icon: Icons.article_outlined,
    kind: FeatureKind.chat,
    systemInstruction:
        'You are Essay Outline, an academic writing coach. Produce well-structured '
        'outlines with a thesis, ordered sections, and key supporting points.',
    hint: 'Give me your essay topic and I will outline it…',
  ),
  CampusFeature(
    title: 'Event Finder',
    subtitle: 'Plan and discover activities',
    icon: Icons.event_available_outlined,
    kind: FeatureKind.chat,
    systemInstruction:
        'You are Event Finder, an upbeat campus events planner. Suggest ideas, '
        'schedules, and checklists for student activities and meetups.',
    hint: 'Describe the kind of event you want to plan…',
  ),
  CampusFeature(
    title: 'Study Planner',
    subtitle: 'Build revision schedules',
    icon: Icons.calendar_month_outlined,
    kind: FeatureKind.chat,
    systemInstruction:
        'You are Study Planner, a productivity mentor. Create realistic revision '
        'timetables broken into focused sessions with clear goals and breaks.',
    hint: 'Tell me your exams and free time to build a plan…',
  ),
];

/// Material 3 landing screen with a responsive grid of campus features.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  int _columnsFor(double width) {
    if (width >= 1000) return 4;
    if (width >= 640) return 3;
    return 2;
  }

  void _open(BuildContext context, CampusFeature feature) {
    final Widget screen = switch (feature.kind) {
      FeatureKind.vision => const VisionScreen(),
      FeatureKind.chat => ChatScreen(
        title: feature.title,
        systemInstruction: feature.systemInstruction,
        hint: feature.hint,
      ),
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = _columnsFor(constraints.maxWidth);
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: EntranceFade(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: LinearGradient(
                                      colors: [
                                        theme.colorScheme.primary,
                                        theme.colorScheme.tertiary,
                                      ],
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CAMPUS AI',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.5,
                                          ),
                                    ),
                                    Text(
                                      'Your AI Engineering Buddy',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Explore your tools',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.05,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final feature = _features[index];
                        return EntranceFade(
                          delay: Duration(milliseconds: 90 * (index + 1)),
                          child: _FeatureCard(
                            feature: feature,
                            onTap: () => _open(context, feature),
                          ),
                        );
                      }, childCount: _features.length),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature, required this.onTap});

  final CampusFeature feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.9),
                      theme.colorScheme.tertiary.withValues(alpha: 0.9),
                    ],
                  ),
                ),
                child: Icon(feature.icon, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feature.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    feature.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
