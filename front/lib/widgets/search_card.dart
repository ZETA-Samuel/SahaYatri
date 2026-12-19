import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import '../theme/app_colors.dart';

class SearchCard extends StatefulWidget {
  final void Function(String, String) onFindRoutes;

  const SearchCard({
    super.key,
    required this.onFindRoutes,
  });

  @override
  State<SearchCard> createState() => _SearchCardState();
}

class _SearchCardState extends State<SearchCard> {
  String? fromLocation;
  String? toLocation;

  Position? currentPosition;

  bool isLoading = false;

  // POKHARA LOCATIONS
  final List<String> locations = [
    'Lakeside',
    'Prithvi Chowk',
    'Mahendrapul',
    'Chipledhunga',
    'Baglung Bus Park',
    'New Road',
    'Birauta',
    'Srijana Chowk',
    'Zero Kilometer',
    'Hallan Chowk',
    'Bagar',
    'Amarsingh Chowk',
    'Matepani',
    'Nadipur',
    'Hospital Chowk',
    'Parsyang',
    'Hemja',
    'Lamachaur',
    'Chhorepatan',
    'Damside',
    'Ratna Chowk',
    'Sabhagriha Chowk',
    'Talchowk',
    'Shishuwa',
    'Pokhara International Airport',
    'Tourist Bus Park',
    'Rambazar',
    'Buddha Chowk',
    'Malepatan',
    'Fulbari',
    'Kahun',
    'Batulechaur',
    'Gairapatan',
    'Simalchaur',
    'Masbar',
    'Baidam',
    'Pame',
    'Khapaudi',
    'Nagdhunga',
    'Chauthe',
    'Gagangauda',
    'Bijayapur',
    'Kahukhola',
    'Archalbot',
    'Bindhyabasini',
    'Deep',
    'Ranipauwa',
    'Lekhnath',
    'Begnas Tal',
    'Sarangkot',
  ];

  // SWAP LOCATIONS
  void swapLocations() {
    setState(() {
      final temporary = fromLocation;
      fromLocation = toLocation;
      toLocation = temporary;
    });
  }

  // GPS LOCATION
  Future<bool> getCurrentLocation() async {
    try {
      final enabled =
          await Geolocator.isLocationServiceEnabled();

      if (!enabled) {
        showMessage('Please enable GPS.');
        return false;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        showMessage('Please allow location access.');
        return false;
      }

      currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      return true;
    } catch (e) {
      showMessage('Unable to retrieve location.');
      return false;
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // OPEN LOCATION SEARCH
  Future<void> openLocationPicker(bool isFrom) async {
    if (isLoading) return;

    final otherLocation =
        isFrom ? toLocation : fromLocation;

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),

      builder: (context) {
        return LocationPicker(
          locations: locations,
          isFrom: isFrom,
          otherLocation: otherLocation,
        );
      },
    );

    if (selected == null || !mounted) return;

    if (selected == 'Current location') {
      setState(() {
        isLoading = true;
      });

      final success = await getCurrentLocation();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      if (!success) return;
    }

    setState(() {
      if (isFrom) {
        fromLocation = selected;
      } else {
        toLocation = selected;
      }
    });
  }

  // LOCATION FIELD
  Widget locationField({
    required String label,
    required String hint,
    required String? value,
    required IconData icon,
    required bool isFrom,
  }) {
    return InkWell(
      onTap: isLoading
          ? null
          : () => openLocationPicker(isFrom),

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),

        child: Row(
          children: [
            Icon(
              icon,
              size: 23,
              color: AppColors.primary,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    value ?? hint,

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      fontSize: 16,

                      fontWeight: value == null
                          ? FontWeight.w400
                          : FontWeight.w600,

                      color: value == null
                          ? AppColors.secondaryText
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

  @override
  Widget build(BuildContext context) {
    final canSearch = fromLocation != null &&
        toLocation != null &&
        !isLoading;

    return Column(
      children: [
        // WHITE SEARCH CARD
        Container(
          padding: const EdgeInsets.fromLTRB(
            16,
            6,
            6,
            6,
          ),

          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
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
                      icon: Icons.my_location,
                      isFrom: true,
                    ),

                    const Divider(
                      height: 8,
                      color: AppColors.border,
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
                onPressed: isLoading ? null : swapLocations,

                icon: const Icon(
                  Icons.swap_vert,
                  size: 26,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // FIND ROUTES BUTTON
        SizedBox(
          width: double.infinity,
          height: 50,

          child: FilledButton.icon(
            onPressed: canSearch
                ? () {
                    widget.onFindRoutes(
                      fromLocation!,
                      toLocation!,
                    );
                  }
                : null,

            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,

              disabledBackgroundColor:
                  AppColors.primary.withAlpha(140),

              disabledForegroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),

            icon: const Icon(
              Icons.near_me_outlined,
              size: 21,
            ),

            label: Text(
              isLoading
                  ? 'Getting location...'
                  : 'Find routes',

              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// SCROLLABLE LOCATION PICKER

class LocationPicker extends StatefulWidget {
  final List<String> locations;
  final bool isFrom;
  final String? otherLocation;

  const LocationPicker({
    super.key,
    required this.locations,
    required this.isFrom,
    required this.otherLocation,
  });

  @override
  State<LocationPicker> createState() =>
      _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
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
    final filteredLocations = widget.locations
        .where(
          (location) =>
              location.toLowerCase().contains(searchQuery),
        )
        .toList();

    if ('current location'.contains(searchQuery)) {
      filteredLocations.insert(0, 'Current location');
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),

      child: SafeArea(
        top: false,

        child: FractionallySizedBox(
          heightFactor: 0.92,

          child: Column(
            children: [
              const SizedBox(height: 12),

              // DRAG HANDLE
              Container(
                width: 42,
                height: 4,

                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 14),

              // SEARCH FIELD
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                child: TextField(
                  controller: searchController,
                  autofocus: true,

                  onChanged: updateSearch,

                  decoration: InputDecoration(
                    hintText: widget.isFrom
                        ? 'Search starting point'
                        : 'Search destination',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primary,
                    ),

                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),

                            onPressed: () {
                              searchController.clear();
                              updateSearch('');
                            },
                          )
                        : null,

                    filled: true,
                    fillColor: AppColors.background,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // RESULTS COUNT
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),

                child: Align(
                  alignment: Alignment.centerLeft,

                  child: Text(
                    '${filteredLocations.length} results',

                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // SCROLLABLE SUGGESTIONS
              Expanded(
                child: filteredLocations.isEmpty
                    ? const Center(
                        child: Text(
                          'No locations found',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      )

                    : Scrollbar(
                        controller: scrollController,
                        thumbVisibility: true,
                        interactive: true,
                        thickness: 4,

                        child: ListView.builder(
                          controller: scrollController,
                          primary: false,

                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior
                                  .onDrag,

                          padding: const EdgeInsets.only(
                            right: 8,
                            bottom: 16,
                          ),

                          itemCount: filteredLocations.length,

                          itemBuilder: (context, index) {
                            final location =
                                filteredLocations[index];

                            final isDisabled =
                                location == widget.otherLocation;

                            final isGPS =
                                location == 'Current location';

                            return ListTile(
                              enabled: !isDisabled,

                              leading: Icon(
                                isGPS
                                    ? Icons.my_location
                                    : Icons.location_on_outlined,

                                color: isGPS
                                    ? Colors.blue
                                    : AppColors.primary,
                              ),

                              title: Text(
                                location,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              subtitle: Text(
                                isDisabled
                                    ? 'Already selected'
                                    : isGPS
                                        ? 'Use device GPS'
                                        : 'Pokhara',

                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),

                              trailing: const Icon(
                                Icons.chevron_right,
                                size: 19,
                              ),

                              onTap: isDisabled
                                  ? null
                                  : () {
                                      Navigator.pop(
                                        context,
                                        location,
                                      );
                                    },
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}