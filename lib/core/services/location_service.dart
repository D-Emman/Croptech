import 'dart:async';
import 'dart:core';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService with ChangeNotifier {
  Position? _currentPosition;
  Placemark? _currentPlacemark;
  bool _isLoading = false;
  bool _permissionGranted = false;
  StreamSubscription<Position>? _positionStream;
  LocationAccuracy _accuracy = LocationAccuracy.best;

  Position? get currentPosition => _currentPosition;
  Placemark? get currentPlacemark => _currentPlacemark;
  bool get isLoading => _isLoading;
  bool get permissionGranted => _permissionGranted;
  bool get hasLocation => _currentPosition != null;

  // Location accuracy presets
  static const LocationAccuracy highAccuracy = LocationAccuracy.best;
  static const LocationAccuracy mediumAccuracy = LocationAccuracy.medium;
  static const LocationAccuracy lowAccuracy = LocationAccuracy.low;

  LocationService() {
    _init();
  }

  Future<void> _init() async {
    // Check permission status on initialization
    await checkPermission();
  }

  Future<bool> checkPermission() async {
    try {
      _isLoading = true;
      notifyListeners();

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      _permissionGranted = permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;

      return _permissionGranted;
    } catch (e) {
      print('Error checking location permission: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Position?> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.medium,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      if (!_permissionGranted) {
        final granted = await checkPermission();
        if (!granted) {
          throw Exception('Location permission not granted');
        }
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: accuracy,
      );

      // Get placemark for current position
      await _getPlacemarkFromPosition(_currentPosition!);

      return _currentPosition;
    } catch (e) {
      print('Error getting current position: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _getPlacemarkFromPosition(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        _currentPlacemark = placemarks.first;
      }
    } catch (e) {
      print('Error getting placemark: $e');
      _currentPlacemark = null;
    }
  }

  Future<List<Placemark>> searchLocation(String query) async {
    try {
      _isLoading = true;
      notifyListeners();

      final locations = await locationFromAddress(query);

      if (locations.isEmpty) {
        return [];
      }

      final placemarks = await placemarkFromCoordinates(
        locations.first.latitude,
        locations.first.longitude,
      );

      return placemarks;
    } catch (e) {
      print('Error searching location: $e');
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Placemark?> getPlacemarkFromCoordinates(
      double latitude,
      double longitude,
      ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      return placemarks.isNotEmpty ? placemarks.first : null;
    } catch (e) {
      print('Error getting placemark from coordinates: $e');
      return null;
    }
  }

  Future<double> calculateDistance(
      double startLat,
      double startLng,
      double endLat,
      double endLng,
      ) async {
    return Geolocator.distanceBetween(
      startLat,
      startLng,
      endLat,
      endLng,
    );
  }

  Future<double> distanceToCurrent(double lat, double lng) async {
    if (_currentPosition == null) {
      await getCurrentPosition();
    }

    if (_currentPosition != null) {
      return calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        lat,
        lng,
      );
    }

    return 0.0;
  }

  String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  String getFormattedAddress() {
    if (_currentPlacemark == null) {
      return 'Location not available';
    }

    final placemark = _currentPlacemark!;
    final addressParts = <String>[];

    if (placemark.street != null && placemark.street!.isNotEmpty) {
      addressParts.add(placemark.street!);
    }
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      addressParts.add(placemark.locality!);
    }
    if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) {
      addressParts.add(placemark.administrativeArea!);
    }
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      addressParts.add(placemark.country!);
    }

    return addressParts.join(', ');
  }

  String getCityState() {
    if (_currentPlacemark == null) {
      return '';
    }

    final placemark = _currentPlacemark!;
    final parts = <String>[];

    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      parts.add(placemark.locality!);
    }
    if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) {
      parts.add(placemark.administrativeArea!);
    }

    return parts.join(', ');
  }

  void startLocationUpdates({
    LocationAccuracy accuracy = LocationAccuracy.medium,
    int distanceFilter = 10,
    Duration interval = const Duration(seconds: 10),
  }) {
    if (!_permissionGranted) return;

    _accuracy = accuracy;

    _positionStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        timeLimit: interval,
      ),
    ).listen((Position position) {
      _currentPosition = position;
      _getPlacemarkFromPosition(position);
      notifyListeners();
    });
  }

  void stopLocationUpdates() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  Future<void> updateAccuracy(LocationAccuracy accuracy) async {
    _accuracy = accuracy;

    if (_positionStream != null) {
      stopLocationUpdates();
      startLocationUpdates(accuracy: accuracy);
    }
  }

  // Save location to storage
  Future<void> saveLocationToStorage() async {
    if (_currentPosition != null) {
      // You would integrate with StorageService here
      // For now, we'll just print
      print('Location saved: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}');
    }
  }

  // Load location from storage
  Future<void> loadLocationFromStorage() async {
    // You would integrate with StorageService here
    // For now, we'll return default location (Bangalore)
    _currentPosition = Position(
      longitude: 77.5946,
      latitude: 12.9716,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,


      altitudeAccuracy: -1, headingAccuracy: 0,
    );

    await _getPlacemarkFromPosition(_currentPosition!);
    notifyListeners();
  }

  // Get approximate location for testing
  Future<Position> getMockLocation() async {
    // Return Bangalore coordinates for testing
    return Position(
      longitude: 77.5946,
      latitude: 12.9716,
      timestamp: DateTime.now(),
      accuracy: 50,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,

      altitudeAccuracy: 0, headingAccuracy: 0,
    );
  }

  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Open location settings
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  // Open app settings for permission
  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  // Calculate area in acres/hectares
  double calculateArea(List<Position> polygon) {
    if (polygon.length < 3) return 0.0;

    double area = 0.0;
    final n = polygon.length;

    for (int i = 0; i < n; i++) {
      final j = (i + 1) % n;
      area += polygon[i].longitude * polygon[j].latitude;
      area -= polygon[j].longitude * polygon[i].latitude;
    }

    area = area.abs() / 2.0;

    // Convert from square degrees to square meters (approximate)
    // This is a rough approximation - for accurate area calculation
    // you would need to use a proper geodesic area calculation library
    final areaInSqMeters = area * 111319.9 * 111319.9 *
        // (_currentPosition?.latitude ?? 0.0).abs().cos();
    (_currentPosition?.latitude ?? 0.0).abs();

    return areaInSqMeters;
  }

  String formatArea(double squareMeters) {
    if (squareMeters < 10000) {
      return '${squareMeters.toStringAsFixed(0)} m²';
    } else {
      final hectares = squareMeters / 10000;
      final acres = hectares * 2.47105;
      return '${hectares.toStringAsFixed(2)} ha (${acres.toStringAsFixed(2)} acres)';
    }
  }

  @override
  void dispose() {
    stopLocationUpdates();
    super.dispose();
  }
}