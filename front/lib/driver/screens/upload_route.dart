import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';

import '../models/driver_route.dart';
import '../services/driver_services.dart';
import '../theme/driver_theme.dart';
import '../widgets/driver_widgets.dart';

class UploadRoute extends StatefulWidget {
  final DriverRoute? existingRoute;

  const UploadRoute({
    super.key,
    this.existingRoute,
  });

  @override
  State<UploadRoute> createState() => _UploadRouteState();
}

class _UploadRouteState extends State<UploadRoute> {
  final formKey = GlobalKey<FormState>();

  final numberController = TextEditingController();
  final nameController = TextEditingController();
  final stopController = TextEditingController();

  String direction = 'Outbound';
  String? fileName;

  List<String> stops = [];

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final route = widget.existingRoute;

    if (route != null) {
      numberController.text = route.number;
      nameController.text = route.name;
      direction = route.direction;
      stops = List<String>.from(route.stops);
    }
  }

  @override
  void dispose() {
    numberController.dispose();
    nameController.dispose();
    stopController.dispose();

    super.dispose();
  }

  // SELECT AND READ CSV FILE

  Future<void> pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (!mounted || files.isEmpty) return;

      final file = files.first;
      final bytes = await file.readAsBytes();

      if (!mounted) return;

      final content = utf8.decode(bytes);
      final rows = csv.decode(content);

      final parsedStops = <String>[];

      for (final row in rows) {
        if (row.isEmpty) continue;

        final name = row.first
            .toString()
            .replaceAll('\uFEFF', '')
            .trim();

        if (name.isEmpty ||
            name.toLowerCase() == 'stop' ||
            name.toLowerCase() == 'stop_name') {
          continue;
        }

        parsedStops.add(name);
      }

      if (parsedStops.length < 2) {
        driverMessage(
          context,
          'Your CSV must contain at least two stops.',
        );

        return;
      }

      setState(() {
        fileName = file.name;
        stops = parsedStops;
      });
    } catch (error) {
      if (!mounted) return;

      driverMessage(
        context,
        'Could not read CSV: $error',
      );
    }
  }

  // ADD STOP MANUALLY

  void addStop() {
    final stop = stopController.text.trim();

    if (stop.isEmpty) return;

    setState(() {
      stops.add(stop);
      stopController.clear();
    });
  }

  // SAVE OR PUBLISH ROUTE

  Future<void> saveRoute(bool published) async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (published && stops.length < 2) {
      driverMessage(
        context,
        'Add at least two stops before publishing.',
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final route = DriverRoute(
        id: widget.existingRoute?.id ??
            DateTime.now()
                .microsecondsSinceEpoch
                .toString(),

        number: numberController.text.trim(),
        name: nameController.text.trim(),
        direction: direction,
        stops: List<String>.from(stops),
        published: published,
      );

      await DriverService.instance.saveRoute(route);

      if (!mounted) return;

      driverMessage(
        context,
        published
            ? 'Route published locally.'
            : 'Route draft saved.',
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      driverMessage(
        context,
        'Unable to save route: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // BUILD SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My routes'),
      ),

      body: SafeArea(
        child: Form(
          key: formKey,

          child: ListView(
            padding: const EdgeInsets.all(18),

            children: [

              // PAGE HEADING

              DriverHeading(
                eyebrow: 'Route management',

                title: widget.existingRoute == null
                    ? 'Upload route'
                    : 'Edit route',

                subtitle:
                    'Add a stop list and check its '
                    'order before publishing.',
              ),

              // ROUTE DETAILS CARD

              DriverCard(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const DriverSection(
                      title: 'Route details',
                    ),

                    const SizedBox(height: 16),

                    const Text('Route number'),

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: numberController,

                      decoration:
                          const InputDecoration(
                        hintText: 'e.g. 22',
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Enter route number';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text('Route name'),

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: nameController,

                      decoration:
                          const InputDecoration(
                        hintText: 'Lakeside Express',
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Enter route name';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text('Direction'),

                    const SizedBox(height: 6),

                    DropdownButtonFormField<String>(
                      initialValue: direction,

                      isExpanded: true,

                      items: const [
                        DropdownMenuItem(
                          value: 'Outbound',
                          child: Text('Outbound'),
                        ),

                        DropdownMenuItem(
                          value: 'Inbound',
                          child: Text('Inbound'),
                        ),
                      ],

                      onChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          direction = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // UPLOAD STOP LIST CARD

              DriverCard(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const DriverSection(
                      title: 'Stop list',
                    ),

                    const SizedBox(height: 12),

                    Container(
                      decoration: BoxDecoration(
                        color: DriverColors.accent,

                        borderRadius:
                            BorderRadius.circular(10),
                      ),

                      child: ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: DriverColors.primary,
                        ),

                        title: Text(
                          fileName ?? 'Upload CSV file',
                        ),

                        subtitle: const Text(
                          'One stop name per row',
                        ),

                        trailing: TextButton(
                          onPressed:
                              isSaving ? null : pickFile,

                          child: Text(
                            fileName == null
                                ? 'Select'
                                : 'Replace',
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'Or add stops manually',
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: stopController,

                            decoration:
                                const InputDecoration(
                              hintText: 'Enter stop name',
                            ),

                            onSubmitted: (_) {
                              addStop();
                            },
                          ),
                        ),

                        const SizedBox(width: 8),

                        IconButton.filled(
                          onPressed: addStop,

                          icon: const Icon(
                            Icons.add,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // STOP ORDER PREVIEW CARD

              DriverCard(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: DriverSection(
                            title: 'Stop order preview',
                          ),
                        ),

                        DriverBadge(
                          text: '${stops.length} stops',
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    if (stops.isEmpty)
                      const Text(
                        'Upload a CSV or add stops.',
                      )
                    else
                      ReorderableListView.builder(
                        shrinkWrap: true,

                        physics:
                            const NeverScrollableScrollPhysics(),

                        buildDefaultDragHandles: false,

                        itemCount: stops.length,

                        onReorderItem:
                            (oldIndex, newIndex) {
                          setState(() {
                            final stop =
                                stops.removeAt(oldIndex);

                            stops.insert(newIndex, stop);
                          });
                        },

                        itemBuilder: (context, index) {
                          return ListTile(
                            key: ValueKey(
                              '$index-${stops[index]}',
                            ),

                            contentPadding:
                                EdgeInsets.zero,

                            leading: DriverNumber(
                              number: '${index + 1}',
                            ),

                            title: Text(stops[index]),

                            trailing: Row(
                              mainAxisSize:
                                  MainAxisSize.min,

                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    size: 18,
                                  ),

                                  onPressed: () {
                                    setState(() {
                                      stops.removeAt(index);
                                    });
                                  },
                                ),

                                ReorderableDragStartListener(
                                  index: index,

                                  child: const Icon(
                                    Icons.drag_handle,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // INFORMATION

              const DriverNotice(
                text:
                    'Published routes are stored on '
                    'this device until backend '
                    'synchronization is connected.',
              ),

              const SizedBox(height: 18),

              // PUBLISH BUTTON

              DriverButton(
                text: isSaving
                    ? 'Saving...'
                    : 'Publish route',

                icon: Icons.publish,

                onPressed: isSaving
                    ? null
                    : () => saveRoute(true),
              ),

              // SAVE DRAFT BUTTON

              TextButton(
                onPressed: isSaving
                    ? null
                    : () => saveRoute(false),

                child: const Text('Save as draft'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}