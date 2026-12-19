import 'package:material_ui/material_ui.dart';

import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';

import 'report_details.dart';

class PassengerInbox extends StatefulWidget {
  const PassengerInbox({super.key});

  @override
  State<PassengerInbox> createState() =>
      _PassengerInboxState();
}

class _PassengerInboxState
    extends State<PassengerInbox> {
  String selectedFilter = 'All';

  final filters = [
    'All',
    'Lost items',
    'Complaints',
  ];

  @override
  Widget build(BuildContext context) {
    final service = DriverService.instance;

    return ListenableBuilder(
      listenable: service,

      builder: (context, child) {
        final reports = service.reports.where(
          (report) {
            if (selectedFilter == 'Lost items') {
              return report.type == 'Lost item';
            }

            if (selectedFilter == 'Complaints') {
              return report.type == 'Complaint';
            }

            return true;
          },
        ).toList();

        return ListView(
          padding: const EdgeInsets.all(18),

          children: [
            const DriverHeading(
              eyebrow: 'Passenger support',
              title: 'Passenger inbox',

              subtitle:
                  'Read lost-item reports and '
                  'passenger feedback.',
            ),

            Container(
              padding: const EdgeInsets.all(4),

              decoration: BoxDecoration(
                color: DriverColors.accent,

                borderRadius: BorderRadius.circular(12),
              ),

              child: Row(
                children: filters.map(
                  (filter) {
                    final selected =
                        selectedFilter == filter;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedFilter = filter;
                          });
                        },

                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 3,
                          ),

                          decoration: BoxDecoration(
                            color: selected
                                ? DriverColors.primary
                                : Colors.transparent,

                            borderRadius:
                                BorderRadius.circular(9),
                          ),

                          alignment: Alignment.center,

                          child: Text(
                            filter,

                            style: TextStyle(
                              fontSize: 12,

                              color: selected
                                  ? Colors.white
                                  : DriverColors.primary,

                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                const Expanded(
                  child: DriverSection(
                    title: 'Recent reports',
                  ),
                ),

                DriverBadge(
                  text: '${service.unreadCount} unread',
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (reports.isEmpty)
              const DriverCard(
                child: Center(
                  child: Text('No matching reports.'),
                ),
              ),

            ...reports.map(
              (report) => Padding(
                padding: const EdgeInsets.only(
                  bottom: 12,
                ),

                child: InkWell(
                  borderRadius:
                      BorderRadius.circular(16),

                  onTap: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => ReportDetails(
                          report: report,
                        ),
                      ),
                    );
                  },

                  child: DriverCard(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Row(
                          children: [
                            Container(
                              padding:
                                  const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color: DriverColors.accent,

                                borderRadius:
                                    BorderRadius.circular(10),
                              ),

                              child: Icon(
                                report.type == 'Lost item'
                                    ? Icons.backpack_outlined
                                    : Icons.feedback_outlined,

                                color: DriverColors.primary,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    report.title,

                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    '${report.type} · '
                                    'Route ${report.busNumber}',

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
                              text: report.status,

                              warning:
                                  report.status == 'New',
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          report.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          report.time,

                          style: const TextStyle(
                            fontSize: 11,
                            color:
                                DriverColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const DriverNotice(
              text:
                  'Demo reports are stored locally. '
                  'Read and respond only when safely parked.',
            ),
          ],
        );
      },
    );
  }
}