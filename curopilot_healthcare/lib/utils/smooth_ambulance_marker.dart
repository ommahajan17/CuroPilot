import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class SmoothAmbulanceMarker extends ImplicitlyAnimatedWidget {
  final LatLng position;
  final double bearing;

  const SmoothAmbulanceMarker({
    Key? key,
    required this.position,
    required this.bearing,
    // 2 seconds matches the standard GPS ping frequency
    Duration duration = const Duration(seconds: 2), 
  }) : super(key: key, duration: duration);

  @override
  AnimatedWidgetBaseState<SmoothAmbulanceMarker> createState() => _SmoothAmbulanceMarkerState();
}

class _SmoothAmbulanceMarkerState extends AnimatedWidgetBaseState<SmoothAmbulanceMarker> {
  Tween<double>? _latTween;
  Tween<double>? _lngTween;
  Tween<double>? _bearingTween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _latTween = visitor(_latTween, widget.position.latitude, (dynamic value) => Tween<double>(begin: value as double)) as Tween<double>?;
    _lngTween = visitor(_lngTween, widget.position.longitude, (dynamic value) => Tween<double>(begin: value as double)) as Tween<double>?;
    _bearingTween = visitor(_bearingTween, widget.bearing, (dynamic value) => Tween<double>(begin: value as double)) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      // Convert degrees to radians for smooth rotation
      angle: _bearingTween!.evaluate(animation) * (3.14159 / 180),
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: Colors.white, shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)],
        ),
        // Use a generic icon, or replace with Image.asset('assets/ambulance.png')
        child: const Icon(Icons.emergency, color: Colors.red, size: 24),
      ),
    );
  }
}