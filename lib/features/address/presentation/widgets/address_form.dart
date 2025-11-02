import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/services/google_maps_service.dart';

class AddressForm extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSubmit;
  final bool isLoading;
  final Map<String, List<String>>? validationErrors;

  const AddressForm({
    super.key,
    this.initialData,
    required this.onSubmit,
    this.isLoading = false,
    this.validationErrors,
  });

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  final _formKey = GlobalKey<FormState>();
  GoogleMapController? _mapController;

  final _searchController = TextEditingController();
  final _labelController = TextEditingController();
  final _streetAddressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();

  LatLng _currentPosition = const LatLng(-6.2088, 106.8456);
  Set<Marker> _markers = {};
  bool _isGettingLocation = false;

  List<PlacePrediction> _placePredictions = [];
  bool _isSearching = false;
  Timer? _searchTimer;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  final FocusNode _searchFocusNode = FocusNode();

  String? _coordinateStatus;
  String? _coordinateMessage;
  bool _isDefault = false;
  Timer? _mapMoveTimer;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _searchFocusNode.addListener(_onSearchFocusChange);

    if (widget.initialData == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _getCurrentLocation();
      });
    }
  }

  void _initializeForm() {
    if (widget.initialData != null) {
      final data = widget.initialData!;
      _labelController.text = data['label'] ?? '';
      _streetAddressController.text = data['street_address'] ?? '';
      _cityController.text = data['city'] ?? '';
      _stateController.text = data['state'] ?? '';
      _postalCodeController.text = data['postal_code'] ?? '';
      _countryController.text = data['country'] ?? 'Indonesia';
      _currentPosition = LatLng(
        data['latitude'] ?? -6.2088,
        data['longitude'] ?? 106.8456,
      );
      _isDefault = data['is_default'] ?? false;
    } else {
      _countryController.text = 'Indonesia';
    }

    _updateMarker();
  }

  void _updateMarker() {
    final newMarker = Marker(
      markerId: const MarkerId('address'),
      position: _currentPosition,
      draggable: true,
      onDragEnd: (LatLng position) {
        setState(() {
          _currentPosition = position;
        });
        _updateMarker();
      },
    );

    setState(() {
      _markers = {newMarker};
    });
  }

  void _onSearchFocusChange() {
    if (!_searchFocusNode.hasFocus) {
      Timer(const Duration(milliseconds: 150), () {
        if (!_searchFocusNode.hasFocus) {
          _hideOverlay();
        }
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      final permission = await Permission.location.request();
      if (permission != PermissionStatus.granted) {
        _showCoordinateStatus(false, 'Izin lokasi ditolak');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 8),
      );

      final newPosition = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentPosition = newPosition;
      });

      _updateMarker();

      if (_mapController != null) {
        await _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(newPosition, 15),
        );
      }

      _showCoordinateStatus(true, 'Lokasi saat ini berhasil ditemukan');
    } catch (e) {
      _showCoordinateStatus(false, 'Gagal mendapatkan lokasi: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        _placePredictions.clear();
      });
      _hideOverlay();
      return;
    }

    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 800), () async {
      if (!mounted) return;

      setState(() {
        _isSearching = true;
      });

      try {
        final predictions = await GoogleMapsService.searchPlaces(query);

        if (mounted) {
          setState(() {
            _placePredictions = predictions;
            _isSearching = false;
          });

          if (predictions.isNotEmpty && _searchFocusNode.hasFocus) {
            _showOverlay();
          } else {
            _hideOverlay();
          }
        }
      } catch (e) {
        if (mounted) {
          AppLogger.error('Error searching places: $e');
          setState(() {
            _placePredictions.clear();
            _isSearching = false;
          });
          _hideOverlay();
        }
      }
    });
  }

  Future<void> _selectPlace(PlacePrediction prediction) async {
    _hideOverlay();
    FocusScope.of(context).unfocus();

    setState(() {
      _searchController.text = prediction.description;
    });

    try {
      final placeDetails = await GoogleMapsService.getPlaceDetails(
        prediction.placeId,
      );

      if (placeDetails != null && mounted) {
        final newPosition = LatLng(
          placeDetails.latitude,
          placeDetails.longitude,
        );

        setState(() {
          _currentPosition = newPosition;
        });

        if (_mapController != null) {
          await _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(newPosition, 17),
          );
        }

        _updateMarker();
        _fillAddressFromPlaceDetails(placeDetails);
        _showCoordinateStatus(true, 'Alamat berhasil ditemukan');
      }
    } catch (e) {
      _showCoordinateStatus(false, 'Gagal mendapatkan detail lokasi');
    }
  }

  void _fillAddressFromPlaceDetails(PlaceDetails placeDetails) {
    setState(() {
      _streetAddressController.text = placeDetails.formattedAddress;

      String city = '';
      String state = '';
      String postalCode = '';
      String country = '';

      for (var component in placeDetails.addressComponents) {
        if (component.types.contains('administrative_area_level_2')) {
          city = component.longName;
        } else if (component.types.contains('administrative_area_level_1')) {
          state = component.longName;
        } else if (component.types.contains('postal_code')) {
          postalCode = component.longName;
        } else if (component.types.contains('country')) {
          country = component.longName;
        }
      }

      _cityController.text = city.replaceAll(
        RegExp(r'^(Kota|Kabupaten)\s+'),
        '',
      );
      _stateController.text = state;
      _postalCodeController.text = postalCode;
      _countryController.text = country.isNotEmpty ? country : 'Indonesia';
    });
  }

  void _showOverlay() {
    _hideOverlay();
    if (_placePredictions.isEmpty || !mounted) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 32,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 60),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _placePredictions.length,
                itemBuilder: (context, index) {
                  final prediction = _placePredictions[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on, size: 20),
                    title: Text(prediction.mainText),
                    subtitle: prediction.secondaryText.isNotEmpty
                        ? Text(prediction.secondaryText)
                        : null,
                    onTap: () => _selectPlace(prediction),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showCoordinateStatus(bool isSuccess, String message) {
    if (!mounted) return;

    setState(() {
      _coordinateStatus = isSuccess ? 'success' : 'error';
      _coordinateMessage = message;
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _coordinateStatus = null;
          _coordinateMessage = null;
        });
      }
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(_currentPosition, 15),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final addressData = {
      'label': _labelController.text.trim(),
      'street_address': _streetAddressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'postal_code': _postalCodeController.text.trim(),
      'country': _countryController.text.trim(),
      'latitude': _currentPosition.latitude,
      'longitude': _currentPosition.longitude,
      'is_default': _isDefault,
    };

    widget.onSubmit(addressData);
  }

  String? _getFieldError(String fieldName) {
    if (widget.validationErrors == null) return null;
    final fieldErrors = widget.validationErrors![fieldName];
    return fieldErrors != null && fieldErrors.isNotEmpty
        ? fieldErrors.first
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchSection(),
            const SizedBox(height: 16),
            _buildMapSection(),
            const SizedBox(height: 16),
            _buildFormFields(),
            const SizedBox(height: 24),
            _buildDefaultCheckbox(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cari Alamat atau Gunakan Peta',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            CompositedTransformTarget(
              link: _layerLink,
              child: TextFormField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Mulai ketik alamat Anda...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _placePredictions.clear();
                            });
                            _hideOverlay();
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _searchPlaces,
                onTap: () {
                  if (_placePredictions.isNotEmpty) {
                    _showOverlay();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition: CameraPosition(
                      target: _currentPosition,
                      zoom: 13,
                    ),
                    markers: _markers,
                    onTap: (LatLng position) {
                      setState(() {
                        _currentPosition = position;
                      });
                      _updateMarker();
                    },
                    mapType: MapType.normal,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    buildingsEnabled: false,
                    trafficEnabled: false,
                    compassEnabled: false,
                    indoorViewEnabled: false,
                    minMaxZoomPreference: const MinMaxZoomPreference(8, 20),
                  ),

                  if (_isGettingLocation)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Mencari lokasi Anda...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Latitude',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              _currentPosition.latitude.toStringAsFixed(6),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Longitude',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              _currentPosition.longitude.toStringAsFixed(6),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                if (_coordinateStatus != null &&
                    _coordinateMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _coordinateStatus == 'success'
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _coordinateStatus == 'success'
                              ? Icons.check_circle
                              : Icons.error,
                          color: _coordinateStatus == 'success'
                              ? Colors.green
                              : Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _coordinateMessage!,
                            style: TextStyle(
                              color: _coordinateStatus == 'success'
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _labelController,
              decoration: InputDecoration(
                labelText: 'Label Alamat (Opsional)',
                hintText: 'Contoh: Rumah, Kantor, Kos',
                prefixIcon: const Icon(Icons.label),
                border: const OutlineInputBorder(),
                errorText: _getFieldError('label'),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _streetAddressController,
              decoration: InputDecoration(
                labelText: 'Alamat Lengkap *',
                prefixIcon: const Icon(Icons.home),
                border: const OutlineInputBorder(),
                errorText: _getFieldError('street_address'),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      labelText: 'Kota/Kabupaten *',
                      prefixIcon: const Icon(Icons.location_city),
                      border: const OutlineInputBorder(),
                      errorText: _getFieldError('city'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    decoration: InputDecoration(
                      labelText: 'Provinsi *',
                      prefixIcon: const Icon(Icons.map),
                      border: const OutlineInputBorder(),
                      errorText: _getFieldError('state'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _postalCodeController,
                    decoration: InputDecoration(
                      labelText: 'Kode Pos *',
                      prefixIcon: const Icon(Icons.mail),
                      border: const OutlineInputBorder(),
                      errorText: _getFieldError('postal_code'),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _countryController,
                    decoration: InputDecoration(
                      labelText: 'Negara *',
                      prefixIcon: const Icon(Icons.public),
                      border: const OutlineInputBorder(),
                      errorText: _getFieldError('country'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultCheckbox() {
    return Card(
      child: CheckboxListTile(
        title: const Text('Jadikan sebagai alamat utama'),
        subtitle: const Text(
          'Alamat ini akan digunakan sebagai alamat default',
        ),
        value: _isDefault,
        onChanged: (value) {
          setState(() {
            _isDefault = value ?? false;
          });
        },
        secondary: const Icon(Icons.star),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: widget.isLoading ? null : _submitForm,
        icon: widget.isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(widget.isLoading ? 'Menyimpan...' : 'Simpan Alamat'),
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colorScheme.primary,
          foregroundColor: context.colorScheme.onPrimary,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _labelController.dispose();
    _streetAddressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    _searchFocusNode.dispose();
    _searchTimer?.cancel();
    _mapMoveTimer?.cancel();
    _hideOverlay();
    _mapController?.dispose();
    super.dispose();
  }
}
