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
      backgroundColor: AppColors.background,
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
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cats.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.15,
                            ),
                        itemBuilder: (context, index) {
                          final cat = cats[index];
                          return Material(
                            color: Colors.white,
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
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.slate100),
                                ),
                                child: Stack(
                                  children: [
                                    if (cat.isPopular)
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.amber50,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Text(
                                            'POPULAR',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.amber700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: cat.bgColor,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Icon(
                                            cat.iconData,
                                            size: 24,
                                            color: cat.fgColor,
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              cat.name,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.slate900,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${cat.nearbyCount} professionals nearby',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.slate500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
