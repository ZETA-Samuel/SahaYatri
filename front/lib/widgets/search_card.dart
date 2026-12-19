import 'package:material_ui/material_ui.dart';

import '../models/location_model.dart';
import '../services/location_service.dart';
import '../theme/app_colors.dart';

class SearchCard extends StatefulWidget {
  // Original frontend parameters
  final LocationModel? from;
  final LocationModel? to;

  final void Function(
    LocationModel,
    LocationModel?,
  )? onChanged;

  // Django backend parameters
  final List<String>? locations;

  final Future<void> Function(
    String,
    String,
  )? onFindRoutes;

  const SearchCard({
    super.key,
    this.from,
    this.to,
    this.onChanged,
    this.locations,
    this.onFindRoutes,
  });

  @override
  State<SearchCard> createState() =>
      _SearchCardState();
}

class _SearchCardState extends State<SearchCard> {
  String? fromLocation;
  String? toLocation;

  bool isLoading = false;

  bool get backendMode =>
      widget.onFindRoutes != null;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    fromLocation = widget.from?.name;
    toLocation = widget.to?.name;
  }

  @override
  void didUpdateWidget(
    covariant SearchCard oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (!backendMode) {
      fromLocation = widget.from?.name;
      toLocation = widget.to?.name;
    }
  }

  // ==========================================
  // AVAILABLE LOCATIONS
  // ==========================================

  List<String> get availableLocations {
    if (widget.locations != null) {
      return widget.locations!
          .where((name) => name.trim().isNotEmpty)
          .toSet()
          .toList();
    }

    return LocationService.getLocations()
        .map((location) => location.name)
        .toList();
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),

          backgroundColor: AppColors.primary,

          behavior: SnackBarBehavior.floating,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ==========================================
  // UPDATE ORIGINAL LOCATION MODELS
  // ==========================================

  void notifyLocationChanged() {
    if (widget.onChanged == null ||
        fromLocation == null) {
      return;
    }

    final locations =
        LocationService.getLocations();

    LocationModel? selectedFrom;
    LocationModel? selectedTo;

    for (final location in locations) {
      if (location.name == fromLocation) {
        selectedFrom = location;
      }

      if (location.name == toLocation) {
        selectedTo = location;
      }
    }

    if (selectedFrom != null) {
      widget.onChanged!(
        selectedFrom,
        selectedTo,
      );
    }
  }

  // ==========================================
  // SWAP LOCATIONS
  // ==========================================

  void swapLocations() {
    if (isLoading) return;

    if (fromLocation == null ||
        toLocation == null) {
      showMessage('Select both locations first.');

      return;
    }

    setState(() {
      final temporary = fromLocation;

      fromLocation = toLocation;
      toLocation = temporary;
    });

    notifyLocationChanged();
  }

  // ==========================================
  // OPEN LOCATION PICKER
  // ==========================================

  Future<void> openLocationPicker(
    bool isFrom,
  ) async {
    if (isLoading) return;

    if (availableLocations.isEmpty) {
      showMessage(
        'No locations available. '
        'Check your backend connection.',
      );

      return;
    }

    final selected =
        await showModalBottomSheet<String>(
      context: context,

      isScrollControlled: true,

      useSafeArea: true,

      showDragHandle: true,

      backgroundColor: AppColors.background,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (context) {
        return LocationPicker(
          locations: availableLocations,

          isFrom: isFrom,

          otherLocation: isFrom
              ? toLocation
              : fromLocation,

          selectedLocation: isFrom
              ? fromLocation
              : toLocation,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isFrom) {
        fromLocation = selected;
      } else {
        toLocation = selected;
      }
    });

    notifyLocationChanged();
  }

  // ==========================================
  // FIND ROUTES USING DJANGO
  // ==========================================

  Future<void> findRoutes() async {
    if (isLoading) return;

    if (fromLocation == null ||
        toLocation == null) {
      showMessage(
        'Please select your starting point '
        'and destination.',
      );

      return;
    }

    if (fromLocation == toLocation) {
      showMessage(
        'Starting point and destination '
        'must be different.',
      );

      return;
    }

    if (widget.onFindRoutes == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      await widget.onFindRoutes!(
        fromLocation!,
        toLocation!,
      );
    } catch (error) {
      showMessage(
        'Unable to find routes. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // INDIVIDUAL LOCATION FIELD
  // ==========================================

  Widget locationField({
    required String label,
    required String hint,
    required String? value,
    required IconData icon,
    required bool isFrom,
  }) {
    return InkWell(
      onTap: () {
        openLocationPicker(isFrom);
      },

      borderRadius: BorderRadius.circular(12),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
        ),

        child: Row(
          children: [
            Icon(
              icon,
              size: 25,
              color: AppColors.primary,
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    label,

                    style: const TextStyle(
                      fontFamily: 'GoogleSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF737B89),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    value ?? hint,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      fontFamily: 'GoogleSans',

                      fontSize: 16,

                      fontWeight: value == null
                          ? FontWeight.w400
                          : FontWeight.w600,

                      color: value == null
                          ? const Color(0xFF9097A2)
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SEARCH CARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),

          decoration: BoxDecoration(
            color: AppColors.surface,

            borderRadius: BorderRadius.circular(20),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    locationField(
                      label: 'From',

                      hint: 'Select starting point',

                      value: fromLocation,

                      icon: Icons.my_location_rounded,

                      isFrom: true,
                    ),

                    const Divider(
                      height: 1,
                      indent: 40,
                      color: Color(0xFFE3E5E9),
                    ),

                    locationField(
                      label: 'To',

                      hint: 'Enter destination',

                      value: toLocation,

                      icon: Icons.location_on_outlined,

                      isFrom: false,
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: isLoading
                    ? null
                    : swapLocations,

                icon: const Icon(
                  Icons.swap_vert_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        // Show this button only when using
        // the backend route search.

        if (backendMode) ...[
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 52,

            child: FilledButton(
              onPressed: isLoading
                  ? null
                  : findRoutes,

              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,

                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),

              child: isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,

                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.near_me_outlined,
                          size: 20,
                        ),

                        SizedBox(width: 8),

                        Text(
                          'Find routes',

                          style: TextStyle(
                            fontFamily: 'GoogleSans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

// ==========================================
// SCROLLABLE LOCATION PICKER
// ==========================================

class LocationPicker extends StatefulWidget {
  final List<String> locations;
  final bool isFrom;
  final String? otherLocation;
  final String? selectedLocation;

  const LocationPicker({
    super.key,
    required this.locations,
    required this.isFrom,
    required this.otherLocation,
    this.selectedLocation,
  });

  @override
  State<LocationPicker> createState() =>
      _LocationPickerState();
}

class _LocationPickerState
    extends State<LocationPicker> {
  final ScrollController scrollController =
      ScrollController();

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();

    super.dispose();
  }

  // ==========================================
  // SEARCH LOCATIONS
  // ==========================================

  void updateSearch(String value) {
    if (scrollController.hasClients) {
      scrollController.jumpTo(0);
    }

    setState(() {
      searchQuery = value.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredLocations =
        widget.locations.where((location) {
      return location
          .toLowerCase()
          .contains(searchQuery);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),

      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.isFrom
                          ? 'Select starting point'
                          : 'Select destination',

                      style: const TextStyle(
                        fontFamily: 'GoogleSans',
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: const Icon(
                      Icons.close_rounded,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // SEARCH BAR

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              child: TextField(
                controller: searchController,

                onChanged: updateSearch,

                decoration: InputDecoration(
                  hintText: 'Search locations',

                  filled: true,

                  fillColor: AppColors.surface,

                  prefixIcon: const Icon(
                    Icons.search_rounded,
                  ),

                  suffixIcon: searchQuery.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            updateSearch('');
                          },

                          icon: const Icon(
                            Icons.clear_rounded,
                          ),
                        ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),

                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 22,
              ),

              child: Text(
                'AVAILABLE LOCATIONS',

                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF737B89),
                  letterSpacing: 0.5,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // LOCATION LIST

            Expanded(
              child: filteredLocations.isEmpty
                  ? const Center(
                      child: Text(
                        'No locations found.',
                      ),
                    )
                  : ListView.separated(
                      controller: scrollController,

                      padding: const EdgeInsets.fromLTRB(
                        16,
                        5,
                        16,
                        20,
                      ),

                      itemCount: filteredLocations.length,

                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 6);
                      },

                      itemBuilder: (context, index) {
                        final location =
                            filteredLocations[index];

                        final selected = location ==
                            widget.selectedLocation;

                        final disabled = location ==
                            widget.otherLocation;

                        return Material(
                          color: selected
                              ? const Color(0xFFD5E2F5)
                              : AppColors.surface,

                          borderRadius:
                              BorderRadius.circular(14),

                          child: ListTile(
                            enabled: !disabled,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                14,
                              ),
                            ),

                            leading: Icon(
                              selected
                                  ? Icons.location_on
                                  : Icons.location_on_outlined,

                              color: disabled
                                  ? Colors.grey
                                  : AppColors.primary,
                            ),

                            title: Text(
                              location,

                              style: TextStyle(
                                fontFamily: 'GoogleSans',

                                fontSize: 16,

                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,

                                color: disabled
                                    ? Colors.grey
                                    : AppColors.primary,
                              ),
                            ),

                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                  )
                                : const Icon(
                                    Icons.chevron_right,
                                    size: 20,
                                  ),

                            onTap: disabled
                                ? null
                                : () {
                                    Navigator.pop(
                                      context,
                                      location,
                                    );
                                  },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}