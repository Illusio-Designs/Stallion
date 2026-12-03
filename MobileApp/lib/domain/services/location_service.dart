import 'dart:async';
import 'dart:io';

import 'package:geocoding/geocoding.dart' as geo_code;
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';

enum LocationAccessStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  locationUnavailable,
}

class LocationService {
  loc.LocationData? locationData;
  String? address;
  LocationAccessStatus lastAccessStatus = LocationAccessStatus.permissionDenied;

  LocationSettings get _locationSettings {
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.best,
        activityType: ActivityType.other,
        distanceFilter: 0,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: false,
      );
    }

    return AndroidSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
      timeLimit: const Duration(seconds: 20),
    );
  }

  Future<bool> _isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<bool> _ensureLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<LocationAccessStatus> _permissionFailureStatus() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      return LocationAccessStatus.permissionPermanentlyDenied;
    }

    final handlerStatus = await Permission.locationWhenInUse.status;
    if (handlerStatus.isPermanentlyDenied) {
      return LocationAccessStatus.permissionPermanentlyDenied;
    }

    return LocationAccessStatus.permissionDenied;
  }

  loc.LocationData _toLocationData(Position position) {
    return loc.LocationData.fromMap({
      'latitude': position.latitude,
      'longitude': position.longitude,
      'accuracy': position.accuracy,
      'altitude': position.altitude,
      'heading': position.heading,
      'speed': position.speed,
      'speed_accuracy': position.speedAccuracy,
      'heading_accuracy': position.headingAccuracy,
      'altitude_accuracy': position.altitudeAccuracy,
      'floor': position.floor,
      'is_mocked': position.isMocked,
    });
  }

  Future<Position?> _readCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: _locationSettings,
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      return Geolocator.getLastKnownPosition();
    }
  }

  Future<loc.LocationData?> getLocation() async {
    lastAccessStatus = LocationAccessStatus.permissionDenied;

    final serviceEnabled = await _isLocationServiceEnabled();
    if (!serviceEnabled) {
      lastAccessStatus = LocationAccessStatus.serviceDisabled;
      return null;
    }

    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) {
      lastAccessStatus = await _permissionFailureStatus();
      return null;
    }

    try {
      final position = await _readCurrentPosition();
      if (position == null) {
        lastAccessStatus = LocationAccessStatus.locationUnavailable;
        locationData = null;
        return null;
      }

      locationData = _toLocationData(position);

      try {
        address = await addressFromLocation(
          position.latitude,
          position.longitude,
        );
      } on Exception {
        address = null;
      }

      lastAccessStatus = LocationAccessStatus.success;
      return locationData;
    } on PermissionDeniedException {
      lastAccessStatus = await _permissionFailureStatus();
      locationData = null;
      return null;
    } on LocationServiceDisabledException {
      lastAccessStatus = LocationAccessStatus.serviceDisabled;
      locationData = null;
      return null;
    } on Exception {
      lastAccessStatus = LocationAccessStatus.locationUnavailable;
      locationData = null;
      return null;
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openAppSettings();

  Future<String> addressFromLocation(double latitude, double longitude) async {
    final placemarks = await geo_code.placemarkFromCoordinates(
      latitude,
      longitude,
    );
    if (placemarks.isNotEmpty) {
      final place = placemarks.first;
      var addressText = '';
      if (place.subLocality != null && place.subLocality!.isNotEmpty) {
        addressText += '${place.subLocality}, ';
      }
      if (place.locality != null && place.locality!.isNotEmpty) {
        addressText += '${place.locality}, ';
      }
      if (place.administrativeArea != null &&
          place.administrativeArea!.isNotEmpty) {
        addressText += '${place.administrativeArea}, ';
      }
      if (place.country != null && place.country!.isNotEmpty) {
        addressText += '${place.country}';
      }
      return addressText.trim();
    }
    return '';
  }
}
