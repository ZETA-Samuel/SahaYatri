import 'package:material_ui/material_ui.dart';
import '../models/driver_route.dart';
import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';

import 'upload_route.dart';

class MyRoutes extends StatelessWidget {
  const MyRoutes({super.key});

  void openEditor(
    BuildContext context, [
    DriverRoute? route,
  ]) {
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => UploadRoute(
          existingRoute: route,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DriverService.instance;

    return ListenableBuilder(
      listenable: service,

      builder: (context, child) {
        return ListView(
          padding: const EdgeInsets.all(18),

          children: [
            const DriverHeading(
              eyebrow: 'Route management',
              title: 'My routes',

              subtitle:
                  'Publish your routes and manage '
                  'existing trips.',
            ),

            DriverCard(
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.upload_file_outlined,
                        size: 32,
                        color: DriverColors.primary,
                      ),

                      SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            Text(
                              'Add a route',

                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'Enter route details and '
                              'upload a stop list.',

                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    DriverColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  DriverButton(
                    text: 'Upload route',
                    icon: Icons.add,

                    onPressed: () {
                      openEditor(context);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                const Expanded(
                  child: DriverSection(
                    title: 'Your routes',
                  ),
                ),

                DriverBadge(
                  text: '${service.routes.length} routes',
                ),
              ],
            ),

            const SizedBox(height: 12),

            ...service.routes.map(
              (route) => Padding(
                padding: const EdgeInsets.only(
                  bottom: 12,
                ),

                child: DriverCard(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          DriverNumber(
                            number: route.number,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [
                                Text(
                                  route.name,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.w700,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  '${route.direction} · '
                                  '${route.stops.length} stops',

                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DriverColors
                                        .secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          DriverBadge(
                            text: route.published
                                ? 'Published'
                                : 'Draft',

                            warning: !route.published,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      const Divider(),

                      Row(
                        children: [
                          if (route.published)
                            Expanded(
                              child: TextButton(
                                onPressed: () async {
                                  await service.selectRoute(
                                    route,
                                  );

                                  if (!context.mounted) {
                                    return;
                                  }

                                  driverMessage(
                                    context,
                                    'Active route updated.',
                                  );
                                },

                                child: Text(
                                  service.currentRoute?.id ==
                                          route.id
                                      ? 'Current route'
                                      : 'Set as current',
                                ),
                              ),
                            )
                          else
                            const Spacer(),

                          TextButton.icon(
                            onPressed: () {
                              openEditor(context, route);
                            },

                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                            ),

                            label: Text(
                              route.published
                                  ? 'Edit route'
                                  : 'Continue editing',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}