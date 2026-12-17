import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  Widget build(BuildContext context) {
    final cats = state.filteredCategories;
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            LocalFixHeader(
              title: 'All services',
              right: IconButton(
                onPressed: () {
                  state.setServiceSearchQuery('');
                  state.selectCategory('All');
                  state.go(AppScreen.technicians);
                },
                icon: const Icon(Icons.tune_rounded, color: AppColors.slate700),
                tooltip: 'Browse all technicians',
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchInputBar(
                      placeholder: 'Search services',
                      value: state.serviceSearchQuery,
                      onChanged: state.setServiceSearchQuery,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      '${cats.length} SERVICES IN ${state.cityShort.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: AppColors.slate400,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (cats.isEmpty)
                      const EmptyState(
                        title: 'No matching services',
                        body: 'Try searching for Electrician, Plumber, or AC Repair.',
                        icon: Icons.search_off_rounded,
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final cols = width >= 600 ? 3 : 2;
                          final textScale = MediaQuery.textScalerOf(context)
                              .scale(1.0)
                              .clamp(1.0, 2.2);
                          final tileHeight = 112 + (58 * textScale);

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: cats.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  mainAxisExtent: tileHeight,
                                ),
                            itemBuilder: (context, index) {
                              final cat = cats[index];
                              return Material(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    state.selectCategory(
                                      cat.name == 'Other' ? 'All' : cat.name,
                                    );
                                    state.go(AppScreen.technicians);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: cat.fgColor.withValues(
                                          alpha: 0.22,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                color: cat.bgColor,
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                              ),
                                              child: Icon(
                                                cat.iconData,
                                                size: 21,
                                                color: cat.fgColor,
                                              ),
                                            ),
                                            if (cat.isPopular) ...[
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.amber50,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          999,
                                                        ),
                                                  ),
                                                  child: const Text(
                                                    'POPULAR',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.amber700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              cat.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.ink(context),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${cat.nearbyCount} professionals nearby',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: AppColors.muted(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            LocalFixBottomNav(
              active: AppScreen.services,
              isTech: state.isTech,
              onSelect: (s) => state.go(s),
              unreadAlertsCount: state.unreadNotificationCount,
            ),
          ],
        ),
      ),
    );
  }
}
