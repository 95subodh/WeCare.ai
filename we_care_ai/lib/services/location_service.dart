import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Service for handling location services and GPS tracking
class LocationService {
  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('Error checking location services: $e');
      return false;
    }
  }

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final newPermission = await Geolocator.requestPermission();
        if (newPermission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  /// Get location updates stream
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
        timeInterval: Duration(seconds: 5), // Update every 5 seconds
      ),
    );
  }

  /// Get address from coordinates
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        return _formatAddress(placemark);
      }
    } catch (e) {
      print('Error getting address: $e');
    }
    return null;
  }

  /// Get coordinates from address
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final location = locations.first;
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      }
    } catch (e) {
      print('Error getting coordinates from address: $e');
    }
    return null;
  }

  /// Calculate distance between two locations
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  /// Check if user is within geofence
  bool isWithinGeofence(
    double userLat,
    double userLon,
    double centerLat,
    double centerLon,
    double radiusInMeters,
  ) {
    final distance = calculateDistance(userLat, userLon, centerLat, centerLon);
    return distance <= radiusInMeters;
  }

  /// Get last known location
  Future<Position?> getLastKnownLocation() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      print('Error getting last known location: $e');
      return null;
    }
  }

  /// Get location accuracy
  Future<LocationAccuracy> getLocationAccuracy() async {
    try {
      return await Geolocator.getLocationAccuracy();
    } catch (e) {
      print('Error getting location accuracy: $e');
      return LocationAccuracy.unknown;
    }
  }

  /// Request location permissions
  Future<LocationPermission> requestLocationPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Check location permission status
  Future<LocationPermission> checkLocationPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Format address for display
  String _formatAddress(Placemark placemark) {
    final parts = [
      placemark.name,
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
      placemark.country,
      placemark.postalCode,
    ].where((part) => part != null && part!.isNotEmpty);

    return parts.join(', ');
  }

  /// Get user's current location with address
  Future<Map<String, dynamic>?> getCurrentLocationWithAddress() async {
    try {
      final position = await getCurrentLocation();
      if (position != null) {
        final address = await getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        return {
          'position': position,
          'address': address,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': position.timestamp,
        };
      }
    } catch (e) {
      print('Error getting location with address: $e');
    }
    return null;
  }

  /// Start tracking for a specific task
  Stream<Map<String, dynamic>> startTaskTracking(String taskId) {
    return getLocationStream().map((position) {
      return {
        'taskId': taskId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'timestamp': position.timestamp,
        'speed': position.speed,
        'altitude': position.altitude,
      };
    });
  }

  /// Calculate travel time between two locations (estimated)
  Duration estimateTravelTime(double lat1, double lon1, double lat2, double lon2) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2);
    // Assume average walking speed of 1.4 m/s
    final estimatedSeconds = (distance / 1.4).round();
    return Duration(seconds: estimatedSeconds);
  }

  /// Get location bounds for a specific area
  Future<Map<String, dynamic>?> getLocationBounds(
    double centerLat,
    double centerLon,
    double radiusInMeters,
  ) async {
    try {
      final north = await Geolocator.distanceBetween(
        centerLat,
        centerLon,
        centerLat + 0.1,
        centerLon,
      );
      final east = await Geolocator.distanceBetween(
        centerLat,
        centerLon,
        centerLat,
        centerLon + 0.1,
      );

      final latDelta = (radiusInMeters / north) * 0.1;
      final lonDelta = (radiusInMeters / east) * 0.1;

      return {
        'north': centerLat + latDelta,
        'south': centerLat - latDelta,
        'east': centerLon + lonDelta,
        'west': centerLon - lonDelta,
        'center': {'lat': centerLat, 'lon': centerLon},
        'radius': radiusInMeters,
      };
    } catch (e) {
      print('Error calculating location bounds: $e');
      return null;
    }
  }

  /// Validate if location is within expected area
  bool validateLocation(
    double userLat,
    double userLon,
    double expectedLat,
    double expectedLon,
    double maxDistanceInMeters,
  ) {
    final distance = calculateDistance(userLat, userLon, expectedLat, expectedLon);
    return distance <= maxDistanceInMeters;
  }
}

/// Location tracking manager for managing multiple tracking sessions
class LocationTrackingManager {
  final LocationService _locationService = LocationService();
  StreamSubscription<Position>? _trackingSubscription;
  List<Map<String, dynamic>> _locationHistory = [];
  String? _currentTaskId;

  /// Start tracking for a task
  void startTracking(String taskId) {
    _currentTaskId = taskId;
    _locationHistory.clear();

    _trackingSubscription = _locationService
        .startTaskTracking(taskId)
        .listen((locationData) {
      _locationHistory.add(locationData);
      // In a real app, you might want to save this to local storage or send to server
    });
  }

  /// Stop tracking
  void stopTracking() {
    _trackingSubscription?.cancel();
    _trackingSubscription = null;
    _currentTaskId = null;
  }

  /// Get location history for current task
  List<Map<String, dynamic>> getLocationHistory() {
    return _locationHistory;
  }

  /// Get current tracking status
  bool isTracking() {
    return _trackingSubscription != null && _currentTaskId != null;
  }

  /// Get current task ID
  String? getCurrentTaskId() {
    return _currentTaskId;
  }

  /// Calculate total distance traveled during tracking
  double getTotalDistanceTraveled() {
    if (_locationHistory.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 1; i < _locationHistory.length; i++) {
      final prev = _locationHistory[i - 1];
      final curr = _locationHistory[i];

      final distance = _locationService.calculateDistance(
        prev['latitude'],
        prev['longitude'],
        curr['latitude'],
        curr['longitude'],
      );
      totalDistance += distance;
    }

    return totalDistance;
  }

  /// Dispose resources
  void dispose() {
    stopTracking();
    _locationHistory.clear();
  }
}