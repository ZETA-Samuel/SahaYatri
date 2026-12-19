import 'package:material_ui/material_ui.dart';

import '../models/driver_report.dart';
import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';

class ReportDetails extends StatefulWidget {
  final DriverReport report;

  const ReportDetails({
    super.key,
    required this.report,
  });

  @override
  State<ReportDetails> createState() =>
      _ReportDetailsState();
}

class _ReportDetailsState
    extends State<ReportDetails> {
  late String status;

  late TextEditingController replyController;

  bool isSaving = false;

  final statuses = [
    'New',
    'Open',
    'In progress',
    'Resolved',
  ];

  @override
  void initState() {
    super.initState();

    status = widget.report.status;

    if (!statuses.contains(status)) {
      status = 'Open';
    }

    replyController = TextEditingController(
      text: widget.report.reply,
    );
  }

  @override
  void dispose() {
    replyController.dispose();
    super.dispose();
  }

  Future<void> saveReport({
    required bool requireReply,
  }) async {
    if (isSaving) return;

    final reply = replyController.text.trim();

    if (requireReply && reply.isEmpty) {
      driverMessage(
        context,
        'Write a reply first.',
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await DriverService.instance.updateReport(
        report: widget.report,
        status: status,
        reply: reply,
      );

      if (!mounted) return;

      driverMessage(
        context,

        requireReply
            ? 'Reply saved locally.'
            : 'Report status updated.',
      );

      if (requireReply) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (!mounted) return;

      driverMessage(
        context,
        'Unable to save report.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Passenger inbox'),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),

          children: [
            DriverHeading(
              eyebrow:
                  '${report.type} · Report ${report.id}',

              title: report.title,

              subtitle:
                  'Reported by ${report.passenger}',
            ),

            DriverCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: DriverSection(
                          title: 'Trip details',
                        ),
                      ),

                      DriverBadge(
                        text: status,
                        warning: status == 'New',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'ROUTE / BUS',

                    style: TextStyle(
                      fontSize: 11,
                      color: DriverColors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${report.busNumber} · ${report.route}',

                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'REPORTED AT',

                    style: TextStyle(
                      fontSize: 11,
                      color: DriverColors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(report.time),
                ],
              ),
            ),

            const SizedBox(height: 18),

            DriverCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const DriverSection(
                    title: 'Passenger message',
                  ),

                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: DriverColors.background,

                      borderRadius:
                          BorderRadius.circular(10),
                    ),

                    child: Text(
                      report.message,

                      style: const TextStyle(
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            DriverCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const DriverSection(
                    title: 'Report status',
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    initialValue: status,

                    items: statuses.map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ),
                    ).toList(),

                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        status = value;
                      });
                    },
                  ),

                  Align(
                    alignment: Alignment.centerRight,

                    child: TextButton(
                      onPressed: isSaving
                          ? null
                          : () => saveReport(
                                requireReply: false,
                              ),

                      child: const Text('Update status'),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const DriverSection(
                    title: 'Reply to passenger',
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: replyController,
                    maxLines: 5,

                    decoration: const InputDecoration(
                      hintText: 'Write a reply...',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            const DriverNotice(
              text:
                  'Replies are saved on this device '
                  'until the messaging API is connected.',
            ),

            const SizedBox(height: 18),

            DriverButton(
              text: isSaving
                  ? 'Saving...'
                  : 'Save reply',

              icon: Icons.send_outlined,

              onPressed: isSaving
                  ? null
                  : () => saveReport(
                        requireReply: true,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}