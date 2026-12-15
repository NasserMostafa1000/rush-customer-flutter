part of 'location_picker_page.dart';

/// Search, map and GPS logic behind the location picker.
abstract class _LocationPickerLogic extends ConsumerState<LocationPickerPage> {
  static const _location = DeviceLocationService();
  final _search = TextEditingController();
  final _address = TextEditingController();
  final _building = TextEditingController();
  final _apartment = TextEditingController();

  /// `home` or `work` when [LocationPickerArgs.askPlaceType].
  late String _placeType = widget.args.placeType ??
      ((widget.args.initial?.placeType ?? '').isEmpty
          ? 'home'
          : widget.args.initial!.placeType);

  String get _typeForPlace => widget.args.askPlaceType
      ? _placeType
      : (widget.args.initial?.placeType ?? '');
  final _searchFocus = FocusNode();
  late double _lat;
  late double _lng;
  bool _locating = false;
  bool _showResults = false;
  bool _mapMovedByUser = false;

  // Live Google search state. `_remote == null` means "not available /
  // failed" → the panel falls back to the local catalog.
  final _places = GooglePlacesService.instance;

  late String _session = _places.newSessionToken();
  Timer? _debounce;
  List<PlaceSuggestion>? _remote;
  bool _remoteLoading = false;
  int _queryId = 0;
  int _geocodeId = 0;
  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    final initial = widget.args.initial;
    // No previous selection: centre the map on the default area but leave
    // every text field empty (no pre-filled demo address).
    _lat = initial?.latitude ?? PlacesCatalog.currentLocation.latitude;
    _lng = initial?.longitude ?? PlacesCatalog.currentLocation.longitude;
    if (initial != null) {
      _search.text = initial.name;
      _address.text = initial.address;
      _building.text = initial.buildingName;
      _apartment.text = initial.apartmentNumber;
    }
    _searchFocus.addListener(() {
      // Results show while the search bar is focused and close when it loses
      // focus (e.g. tapping the map or the keyboard's done key).
      setState(() => _showResults = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _address.dispose();
    _building.dispose();
    _apartment.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Place _composePlace({
    required String name,
    required String address,
    required double lat,
    required double lng,
  }) {
    return Place(
      name: name,
      address: address,
      latitude: lat,
      longitude: lng,
      buildingName: _building.text.trim(),
      apartmentNumber: _apartment.text.trim(),
      placeType: _typeForPlace,
    );
  }

  void _onSearchChanged(String value) {
    setState(() => _showResults = true);
    _debounce?.cancel();
    final q = value.trim();
    if (q.length < 2) {
      _queryId++;
      setState(() {
        _remote = null;
        _remoteLoading = false;
      });
      return;
    }
    setState(() => _remoteLoading = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final id = ++_queryId;
      final results = await _places.autocomplete(
        q,
        latitude: _lat,
        longitude: _lng,
        sessionToken: _session,
        languageCode: _lang,
      );
      if (!mounted || id != _queryId) return;
      setState(() {
        _remote = results;
        _remoteLoading = false;
      });
    });
  }

  Future<void> _pickSuggestion(PlaceSuggestion s) async {
    setState(() => _remoteLoading = true);
    final place = await _places.details(
      s.placeId,
      sessionToken: _session,
      languageCode: _lang,
    );
    if (!mounted) return;
    setState(() => _remoteLoading = false);
    // Session ends with a details call; start a fresh one for the next search.
    _session = _places.newSessionToken();
    if (place == null) {
      context.showSnackBar(context.l10n.noResults, isError: true);
      return;
    }
    _applyPlace(place);
  }

  void _applyPlace(Place place) {
    _geocodeId++; // cancel any pending pin lookup
    setState(() {
      _lat = place.latitude;
      _lng = place.longitude;
      _search.text = place.name;
      _address.text = place.address;
      if (place.buildingName.isNotEmpty) {
        _building.text = place.buildingName;
      }
      if (place.apartmentNumber.isNotEmpty) {
        _apartment.text = place.apartmentNumber;
      }
      _showResults = false;
    });
    _searchFocus.unfocus();
  }

  void _onMapMoved(double lat, double lng) {
    // Ignore the no-op camera events Google Maps emits while first laying out.
    if ((lat - _lat).abs() > 1e-6 || (lng - _lng).abs() > 1e-6) {
      _mapMovedByUser = true;
    }
    _lat = lat;
    _lng = lng;
  }

  void _syncFromMap() {
    // The map fires "idle" once on open; only fill the fields after the user
    // has actually dragged the map, so a fresh picker stays empty.
    if (!_mapMovedByUser) return;
    _reverseGeocodePin();
  }

  Future<void> _reverseGeocodePin() async {
    final id = ++_geocodeId;
    final lat = _lat;
    final lng = _lng;
    final remote = await _places.reverseGeocode(lat, lng, languageCode: _lang);
    // A newer drag finished while we were waiting — drop this answer.
    if (!mounted || id != _geocodeId) return;
    final place = remote ??
        PlacesCatalog.placeFromCoordinates(
          lat,
          lng,
          pinnedLabel: context.l10n.pinnedLocation,
        );
    setState(() {
      if (!_searchFocus.hasFocus) {
        _search.text = place.name;
      }
      _address.text = place.address;
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    final result = await _location.resolveCurrent(
      currentLocationLabel: context.l10n.currentLocation,
    );
    if (!mounted) return;
    setState(() => _locating = false);
    if (!result.fromGps) {
      context.showSnackBar(
        context.l10n.locationPermissionDenied,
        isError: true,
      );
    }
    // Real street address for the GPS fix when Geocoding is available.
    final geo = result.fromGps
        ? await _places.reverseGeocode(
            result.place.latitude,
            result.place.longitude,
            languageCode: _lang,
          )
        : null;
    if (!mounted) return;
    _applyPlace(
      Place(
        name: context.l10n.currentLocation,
        address: geo?.address ?? result.place.address,
        latitude: result.place.latitude,
        longitude: result.place.longitude,
        buildingName: _building.text.trim(),
        apartmentNumber: _apartment.text.trim(),
        placeType: _typeForPlace,
      ),
    );
  }

  void _confirm() {
    final address = _address.text.trim();
    if (address.isEmpty) {
      context.showSnackBar(context.l10n.addressRequired, isError: true);
      return;
    }
    final place = _composePlace(
      name: _search.text.trim().isEmpty ? address : _search.text.trim(),
      address: address,
      lat: _lat,
      lng: _lng,
    );
    context.pop(place);
  }
}
