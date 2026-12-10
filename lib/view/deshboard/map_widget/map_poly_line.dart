// import 'package:customer/View/textstyle/apptextstyle.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:get/get.dart';
// import 'dart:math' as math;
// import 'package:latlong2/latlong.dart';
// import '../../../Controller/Home/home-controller.dart';
//
// class MapScreen extends StatefulWidget {
//   const MapScreen({super.key});
//
//   @override
//   State<MapScreen> createState() => _MapScreenState();
// }
//
// class _MapScreenState extends State<MapScreen> {
//   final c = Get.isRegistered<SwapController>()
//       ? Get.find<SwapController>()
//       : Get.put(SwapController());
//
//   final MapController mapController = MapController();
//   int _lastFittedRouteCount = -1;
//
//   void _fitRouteBounds(LatLng pickupLatLng, LatLng dropLatLng) {
//     if (!mounted) return;
//     final List<LatLng> points = [pickupLatLng, dropLatLng];
//     if (c.routePoints.isNotEmpty) {
//       points.addAll(c.routePoints);
//     }
//     if (c.driverLat.value != 0.0 && c.driverLng.value != 0.0) {
//       points.add(LatLng(c.driverLat.value, c.driverLng.value));
//     }
//     try {
//       final bounds = LatLngBounds.fromPoints(points);
//       mapController.fitCamera(
//         CameraFit.bounds(
//           bounds: bounds,
//           padding: const EdgeInsets.all(60),
//         ),
//       );
//     } catch (e) {
//       debugPrint("Fit camera error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<SwapController>(
//       id: "map",
//       builder: (c) {
//         if (c.selectedPickUPLat == 0.0 ||
//             c.selectedPickUPLon == 0.0 ||
//             c.selectedDropLat == 0.0 ||
//             c.selectedDropLon == 0.0) {
//           return Center(
//             child: Text(
//               "Select Pickup and Drop to view map",
//               textAlign: TextAlign.center,
//               maxLines: 2,
//               style: AppTextStyles.heading(),
//             ),
//           );
//         }
//
//         final pickupLatLng = LatLng(c.selectedPickUPLat, c.selectedPickUPLon);
//         final dropLatLng = LatLng(c.selectedDropLat, c.selectedDropLon);
//
//         /// 🔥 AUTO FIT ROUTE: Jab map ready ho ya routePoints load hon
//         if (c.isMapReady && _lastFittedRouteCount != c.routePoints.length) {
//           _lastFittedRouteCount = c.routePoints.length;
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             _fitRouteBounds(pickupLatLng, dropLatLng);
//           });
//         }
//
//         return FlutterMap(
//           mapController: mapController,
//           options: MapOptions(
//             initialCenter: LatLng(
//               (pickupLatLng.latitude + dropLatLng.latitude) / 2,
//               (pickupLatLng.longitude + dropLatLng.longitude) / 2,
//             ),
//             initialZoom: 12,
//             minZoom: 3,
//             maxZoom: 18,
//             onMapReady: () {
//               c.isMapReady = true;
//               Future.delayed(const Duration(milliseconds: 300), () {
//                 _fitRouteBounds(pickupLatLng, dropLatLng);
//               });
//               c.update(["map"]);
//             },
//           ),
//           children: [
//             TileLayer(
//               urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
//               subdomains: const ['a', 'b', 'c'],
//               userAgentPackageName: 'com.example.customer',
//               maxZoom: 19,
//             ),
//
//             /// Polyline
//             // Obx(() {
//             //   List<LatLng> pointsToShow;
//             //   if (c.driverToDropoffPolyline.isNotEmpty) {
//             //     pointsToShow = c.driverToDropoffPolyline.toList();
//             //   } else {
//             //     pointsToShow = c.routePoints;
//             //   }
//             //
//             //   if (pointsToShow.isEmpty) return const SizedBox();
//             //
//             //   return PolylineLayer(
//             //     polylines: [
//             //       Polyline(
//             //         points: pointsToShow,
//             //         strokeWidth: 4,
//             //         color: Colors.deepPurpleAccent,
//             //       ),
//             //     ],
//             //   );
//             // }),
//             ///
//             // Obx(() {
//             //   List<LatLng> pointsToShow;
//             //   if (c.driverToDropoffPolyline.isNotEmpty) {
//             //     pointsToShow = c.driverToDropoffPolyline.toList();
//             //   } else {
//             //     pointsToShow = c.routePoints;
//             //   }
//             //
//             //   if (pointsToShow.length < 2) {
//             //     return const SizedBox();
//             //   }
//             //
//             //   return PolylineLayer(
//             //     polylines: [
//             //       Polyline(
//             //         points: pointsToShow,
//             //         strokeWidth: 4,
//             //         color: Colors.deepPurpleAccent,
//             //       ),
//             //     ],
//             //   );
//             // }),
//             /// Purple polyline: Progressive removal as car moves along route
//             Obx(() {
//               final List<LatLng> points = c.driverToDropoffPolyline.isNotEmpty
//                   ? c.driverToDropoffPolyline.toList()
//                   : (c.routePoints.length >= 2 ? c.routePoints.toList() : []);
//
//               if (points.length < 2) {
//                 return const SizedBox();
//               }
//
//               return PolylineLayer(
//                 polylines: [
//                   Polyline(
//                     points: points,
//                     strokeWidth: 5,
//                     color: Colors.deepPurpleAccent,
//                   ),
//                 ],
//               );
//             }),
//             MarkerLayer(
//               markers: [
//                 ///=======================================================   Pick up Marker
//                 Marker(
//                   point: pickupLatLng,
//                   width: 40,
//                   height: 40,
//                   child: const Icon(
//                     Icons.location_on,
//                     color: Colors.green,
//                     size: 40,
//                   ),
//                 ),
//
//                 ///                                                                      VIA 1
//                 if (c.showVia1.value && c.via1Lat != 0.0 && c.via1Lon != 0.0)
//                   Marker(
//                     point: LatLng(c.via1Lat, c.via1Lon),
//                     width: 80,
//                     height: 70,
//                     child: const Icon(
//                       Icons.location_pin,
//                       color: Colors.blue,
//                       size: 30,
//                     ),
//                   ),
//
//                 ///                                                                   VIA 2
//                 if (c.showVia2.value && c.via2Lat != 0.0 && c.via2Lon != 0.0)
//                   Marker(
//                     point: LatLng(c.via2Lat, c.via2Lon),
//                     width: 80,
//                     height: 70,
//                     child: const Icon(
//                       Icons.location_pin,
//                       color: Colors.blue,
//                       size: 30,
//                     ),
//                   ),
//
//                 ///                                                            Drop Off marker
//                 Marker(
//                   point: dropLatLng,
//                   width: 40,
//                   height: 40,
//                   child: const Icon(
//                     Icons.location_pin,
//                     color: Colors.red,
//                     size: 40,
//                   ),
//                 ),
//               ],
//             ),
//
//             /// 🔥 DRIVER → PICKUP POLYLINE (Orange, progressive removal)
//             Obx(() {
//               if (c.hasReachedPickup.value) {
//                 return const SizedBox();
//               }
//
//               final List<LatLng> points =
//               c.driverToPickupPolyline.toList();
//
//               if (points.length < 2) {
//                 return const SizedBox();
//               }
//
//               return PolylineLayer(
//                 polylines: [
//                   Polyline(
//                     points: points,
//                     strokeWidth: 5,
//                     color: Colors.orange,
//                   ),
//                 ],
//               );
//             }),
//             // Obx(() {
//             //   if (c.hasReachedPickup.value || c.driverToPickupPolyline.length < 2) return const SizedBox();
//             //
//             //   return PolylineLayer(
//             //     polylines: [
//             //       Polyline(
//             //         points: List<LatLng>.from(c.driverToPickupPolyline),
//             //         strokeWidth: 5,
//             //         color: Colors.orange,
//             //       ),
//             //     ],
//             //   );
//             // }),
//             ///                          car wala obs
//             // Obx(() {
//             //   if (c.driverLat.value == 0.0 || c.driverLng.value == 0.0) return const SizedBox();
//             //
//             //   LatLng rawTarget = LatLng(c.driverLat.value, c.driverLng.value);
//             //
//             //   // 🔥 Phase 1 (Going to Pickup): use Orange route ONLY
//             //   // 🔥 Phase 2 (Trip to Drop-off): use Purple route ONLY
//             //   List<LatLng> activeRoute = [];
//             //   if (!c.hasReachedPickup.value) {
//             //     if (c.driverRoutePoints.isNotEmpty) {
//             //       activeRoute = c.driverRoutePoints;
//             //     } else if (c.driverToPickupPolyline.isNotEmpty) {
//             //       activeRoute = c.driverToPickupPolyline.toList();
//             //     }
//             //   } else if (c.fullTripRoutePoints.isNotEmpty) {
//             //     activeRoute = c.fullTripRoutePoints;
//             //   } else if (c.routePoints.isNotEmpty) {
//             //     activeRoute = c.routePoints;
//             //   }
//             //
//             //   LatLng targetLatLng = rawTarget;
//             //   if (activeRoute.isNotEmpty) {
//             //     targetLatLng = _snapToPolyline(targetLatLng, activeRoute);
//             //   }
//             //
//             //   return AnimatedCarMarker(
//             //     driverLocation: targetLatLng,
//             //     routePoints: activeRoute,
//             //     mapController: mapController,
//             //   );
//             // }),
//
//             Obx(() {
//               // ==========================================================
//               // DRIVER GPS VALIDATION
//               // ==========================================================
//
//               if (c.driverLat.value == 0.0 ||
//                   c.driverLng.value == 0.0) {
//                 return const SizedBox();
//               }
//
//               final LatLng rawDriverPosition = LatLng(
//                 c.driverLat.value,
//                 c.driverLng.value,
//               );
//
//               // ==========================================================
//               // ACTIVE ROUTE
//               // ==========================================================
//
//               List<LatLng> activeRoute = [];
//
//               // ----------------------------------------------------------
//               // PHASE 1: DRIVER -> PICKUP
//               // ----------------------------------------------------------
//
//               if (!c.hasReachedPickup.value && (c.driverRoutePoints.length >= 2 || c.driverToPickupPolyline.length >= 2)) {
//                 if (c.driverRoutePoints.length >= 2) {
//                   activeRoute = c.driverRoutePoints.toList();
//                 } else {
//                   activeRoute = c.driverToPickupPolyline.toList();
//                 }
//               } else {
//                 if (c.fullTripRoutePoints.length >= 2) {
//                   activeRoute = c.fullTripRoutePoints.toList();
//                 } else if (c.routePoints.length >= 2) {
//                   activeRoute = c.routePoints.toList();
//                 }
//               }
//
//               // ==========================================================
//               // SNAP DRIVER GPS TO ROAD
//               // ==========================================================
//
//               LatLng targetPosition =
//                   rawDriverPosition;
//
//               if (activeRoute.length >= 2) {
//                 targetPosition = _snapToPolyline(
//                   rawDriverPosition,
//                   activeRoute,
//                 );
//               }
//
//               // ==========================================================
//               // ANIMATED CAR
//               // ==========================================================
//
//               return AnimatedCarMarker(
//                 key: ValueKey("driver_${c.selectedPickUPLat}_${c.selectedPickUPLon}"),
//                 driverLocation: targetPosition,
//                 routePoints: activeRoute,
//                 mapController: mapController,
//               );
//             }),
//             ///                                                       DISTANCE LABEL ON TOP RIGHT
//             if (c.routeCenterPoint != null)
//               Positioned(
//                 top: 15,
//                 right: 15,
//                 child: Container(
//                   width: 100,
//                   height: 50,
//                   alignment: Alignment.center,
//                   padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
//                   decoration: BoxDecoration(
//                     color: Colors.black,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: const [
//                       BoxShadow(color: Colors.black26, blurRadius: 4),
//                     ],
//                   ),
//                   child: Text(
//                     "${c.totalRouteDistanceMiles.toStringAsFixed(2)} miles \n${c.estimatedTimeText}",
//                     textAlign: TextAlign.center,
//                     style: AppTextStyles.small(size: 10),
//                   ),
//                 ),
//               ),
//
//             Positioned(
//               bottom: 20,
//               right: 15,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // 🚗 Center on Driver Button
//                   if (c.driverLat.value != 0.0 && c.driverLng.value != 0.0)
//                     FloatingActionButton(
//                       heroTag: "btn_driver_center",
//                       mini: true,
//                       backgroundColor: Colors.white,
//                       elevation: 3,
//                       onPressed: () {
//                         // 🚗 Car ki actual snapped position pe focus karo
//                         LatLng rawTarget = LatLng(c.driverLat.value, c.driverLng.value);
//
//                         List<LatLng> activeRoute = [];
//                         if (!c.hasReachedPickup.value) {
//                           if (c.driverRoutePoints.isNotEmpty) {
//                             activeRoute = c.driverRoutePoints;
//                           } else if (c.driverToPickupPolyline.isNotEmpty) {
//                             activeRoute = c.driverToPickupPolyline.toList();
//                           }
//                         } else if (c.fullTripRoutePoints.isNotEmpty) {
//                           activeRoute = c.fullTripRoutePoints;
//                         } else if (c.routePoints.isNotEmpty) {
//                           activeRoute = c.routePoints;
//                         }
//
//                         LatLng carPos = rawTarget;
//                         if (activeRoute.isNotEmpty) {
//                           carPos = _snapToPolyline(rawTarget, activeRoute);
//                         }
//
//                         mapController.move(carPos, 16);
//                       },
//                       child: const Icon(
//                         Icons.navigation_rounded,
//                         color: Colors.orange,
//                         size: 20,
//                       ),
//                     ),
//                   if (c.driverLat.value != 0.0 && c.driverLng.value != 0.0)
//                     const SizedBox(height: 8),
//                   // 🗺️ Fit Route Bounds Button
//                   FloatingActionButton(
//                     heroTag: "btn_fit_route",
//                     mini: true,
//                     backgroundColor: Colors.white,
//                     elevation: 3,
//                     onPressed: () {
//                       _fitRouteBounds(pickupLatLng, dropLatLng);
//                     },
//                     child: const Icon(
//                       Icons.center_focus_strong_rounded,
//                       color: Colors.black87,
//                       size: 20,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
//
// class AnimatedCarMarker extends StatefulWidget {
//   final LatLng driverLocation;
//   final List<LatLng> routePoints;
//   final MapController mapController;
//
//   const AnimatedCarMarker({
//     super.key,
//     required this.driverLocation,
//     required this.routePoints,
//     required this.mapController,
//   });
//
//   @override
//   State<AnimatedCarMarker> createState() => _AnimatedCarMarkerState();
// }
//
// class _AnimatedCarMarkerState extends State<AnimatedCarMarker>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<LatLng> _positionAnimation;
//
//   // ============================================================
//   // GPS tolerance
//   //
//   // GPS mein bohat chota difference aa sakta hai.
//   // Itna difference movement nahi maana jayega.
//   // ============================================================
//
//   static const double gpsMovementToleranceMeters = 0.4;
//
//   // ============================================================
//   // State
//   // ============================================================
//
//   LatLng? _previousAnimatedPosition;
//
//   LatLng? _lastGpsPosition;
//
//   DateTime? _lastGpsTimestamp;
//
//   // ignore: prefer_final_fields
//   int _smoothedGpsIntervalMs = 1000;
//
//   double _smoothedBearing = 0.0;
//
//   bool _isInitialPlacement = true;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // ==========================================================
//     // Animation controller
//     // ==========================================================
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 5),
//     );
//
//     // ==========================================================
//     // Initial position
//     // ==========================================================
//
//     _lastGpsPosition = widget.driverLocation;
//
//     _positionAnimation = PolylineTween(
//       [widget.driverLocation],
//     ).animate(_controller);
//
//     // 🎯 Set car face in the road direction
//     if (widget.routePoints.length >= 2) {
//       _smoothedBearing = _getRoadBearingAt(widget.driverLocation, widget.routePoints);
//     }
//
//     // ==========================================================
//     // Every animation frame — trim polyline
//     // ==========================================================
//
//     _controller.addListener(() {
//       final currentPos = _positionAnimation.value;
//
//       if (Get.isRegistered<SwapController>()) {
//         final ctrl = Get.find<SwapController>();
//
//         // Current animated position controller mein save karo
//         ctrl.lastAnimatedCarPos = currentPos;
//
//         // Purple/Orange polyline ko car ke current position tak trim karo
//         ctrl.trimDriverPolyline(currentPos);
//       }
//     });
//   }
//
//   /// 🎯 Helper: Get road bearing at current position so car face always aligns with the road
//   double _getRoadBearingAt(LatLng pos, List<LatLng> route) {
//     if (route.length < 2) return 0.0;
//     int seg = _getSegmentIndex(pos, route);
//     if (seg >= route.length - 1) seg = route.length - 2;
//     return _calculateBearing(route[seg], route[seg + 1]);
//   }
//
//   // ============================================================
//   // DID UPDATE WIDGET
//   //
//   // Jab API se new driver LatLng aati hai,
//   // parent widget update hota hai aur ye method call hota hai.
//   // ============================================================
//   ///
//   // @override
//   // void didUpdateWidget(AnimatedCarMarker oldWidget) {
//   //   super.didUpdateWidget(oldWidget);
//   //
//   //   final LatLng newGpsLocation = widget.driverLocation;
//   //
//   //   // 🛡️ Jab new job aati hai, car apni starting jagah still (ruki hui) dikhe
//   //   // aur uska face road ki taraf ho
//   //   if (_isInitialPlacement) {
//   //     _isInitialPlacement = false;
//   //     _lastGpsPosition = newGpsLocation;
//   //     _lastGpsTimestamp = DateTime.now();
//   //
//   //     LatLng snapped = newGpsLocation;
//   //     if (widget.routePoints.length >= 2) {
//   //       snapped = _snapToPolyline(newGpsLocation, widget.routePoints);
//   //       _smoothedBearing = _getRoadBearingAt(snapped, widget.routePoints);
//   //     }
//   //     _positionAnimation = PolylineTween([snapped]).animate(_controller);
//   //     return;
//   //   }
//   //
//   //   // ==========================================================
//   //   // Check if the route has changed (e.g. driver re-routed / deviated)
//   //   // ==========================================================
//   //   final bool routeChanged = widget.routePoints.length != oldWidget.routePoints.length ||
//   //       (widget.routePoints.isNotEmpty && oldWidget.routePoints.isNotEmpty &&
//   //           (widget.routePoints.first != oldWidget.routePoints.first ||
//   //            widget.routePoints.last != oldWidget.routePoints.last));
//   //
//   //   // 🎯 Jab route change ho, to gari foran naye polyline par apne LatLng par switch kare
//   //   // ghoom ya loop kar ke na aaye, direct naye polyline par baithe aur aage move kare
//   //   if (routeChanged) {
//   //     _lastGpsPosition = newGpsLocation;
//   //     _lastGpsTimestamp = DateTime.now();
//   //
//   //     LatLng snapped = newGpsLocation;
//   //     if (widget.routePoints.length >= 2) {
//   //       snapped = _snapToPolyline(newGpsLocation, widget.routePoints);
//   //       _smoothedBearing = _getRoadBearingAt(snapped, widget.routePoints);
//   //     }
//   //     _previousAnimatedPosition = snapped;
//   //     _positionAnimation = PolylineTween([snapped]).animate(_controller);
//   //     return;
//   //   }
//   //
//   //   final LatLng? previousGps = _lastGpsPosition;
//   //
//   //   if (previousGps != null) {
//   //     final double gpsDistance = _distanceInMeters(
//   //       previousGps,
//   //       newGpsLocation,
//   //     );
//   //
//   //     debugPrint(
//   //       "🚗 GPS UPDATE\n"
//   //           "Previous: ${previousGps.latitude}, ${previousGps.longitude}\n"
//   //           "New: ${newGpsLocation.latitude}, ${newGpsLocation.longitude}\n"
//   //           "Distance: ${gpsDistance.toStringAsFixed(2)} meters",
//   //     );
//   //
//   //     // ========================================================
//   //     // Driver same location par hai
//   //     // ========================================================
//   //     if (gpsDistance < gpsMovementToleranceMeters) {
//   //       if (!_controller.isAnimating) {
//   //         _controller.stop();
//   //       }
//   //       _lastGpsPosition = newGpsLocation;
//   //       return;
//   //     }
//   //   }
//   //
//   //   // ==========================================================
//   //   // Last GPS position update
//   //   // ==========================================================
//   //
//   //   _lastGpsPosition = newGpsLocation;
//   //
//   //   // ==========================================================
//   //   // IMPORTANT:
//   //   //
//   //   // Animation ke beech mein agar new GPS aa gayi hai,
//   //   // to RAW previous GPS se start nahi karna.
//   //   //
//   //   // Current animated car position se continue karna hai.
//   //   // ==========================================================
//   //
//   //   LatLng startPosition;
//   //
//   //   if (_controller.isAnimating) {
//   //     startPosition = _positionAnimation.value;
//   //   } else {
//   //     startPosition = _positionAnimation.value;
//   //
//   //     // Agar animation stopped thi aur valid previous position hai
//   //     if (startPosition.latitude == 0.0 &&
//   //         startPosition.longitude == 0.0) {
//   //       startPosition = oldWidget.driverLocation;
//   //     }
//   //   }
//   //
//   //   // ==========================================================
//   //   // Route par current position snap karo
//   //   // ==========================================================
//   //
//   //   if (widget.routePoints.length >= 2) {
//   //     startPosition = _snapToPolyline(
//   //       startPosition,
//   //       widget.routePoints,
//   //     );
//   //   }
//   //
//   //   // ==========================================================
//   //   // New GPS target bhi route par snap hoga
//   //   // ==========================================================
//   //
//   //   LatLng targetPosition = newGpsLocation;
//   //
//   //   if (widget.routePoints.length >= 2) {
//   //     targetPosition = _snapToPolyline(
//   //       newGpsLocation,
//   //       widget.routePoints,
//   //     );
//   //   }
//   //
//   //   // ==========================================================
//   //   // Current animated position → new GPS position
//   //   // ==========================================================
//   //
//   //   final List<LatLng> path = _getPolylinePath(
//   //     startPosition,
//   //     targetPosition,
//   //     widget.routePoints,
//   //   );
//   //
//   //   if (path.length < 2) {
//   //     debugPrint(
//   //       "⚠️ Animation path invalid",
//   //     );
//   //     return;
//   //   }
//   //
//   //   final PolylineTween tween = PolylineTween(path);
//   //
//   //   // ==========================================================
//   //   // Calculate actual distance in meters
//   //   // ==========================================================
//   //
//   //   final double distanceMeters =
//   //   _calculatePathDistanceMeters(path);
//   //
//   //   if (distanceMeters <= 0.5) {
//   //     return;
//   //   }
//   //
//   //   // ==========================================================
//   //   // Dynamic Speed & Duration:
//   //   // Track exact time elapsed between consecutive GPS updates.
//   //   // Animation duration dynamically matches how long the driver took
//   //   // to drive this distance in real life:
//   //   // - Fast driving => Fast car animation
//   //   // - Slow driving in traffic => Slow car animation
//   //   // ==========================================================
//   //
//   //   final DateTime now = DateTime.now();
//   //   if (_lastGpsTimestamp != null) {
//   //     final int elapsedMs = now.difference(_lastGpsTimestamp!).inMilliseconds;
//   //     if (elapsedMs >= 200 && elapsedMs <= 4000) {
//   //       _smoothedGpsIntervalMs = (_smoothedGpsIntervalMs * 0.2 + elapsedMs * 0.8).round();
//   //     }
//   //   }
//   //   _lastGpsTimestamp = now;
//   //
//   //   // 🎯 Matched to actual 1-second GPS stream from driver:
//   //   // Car moves continuously without any freeze, lag, or stutter!
//   //   ///====================================================================     dURATION
//   //
//   //   // int durationMs = _smoothedGpsIntervalMs.clamp(800, 2000);
//   //   int durationMs = (_smoothedGpsIntervalMs * 1.5).round().clamp(800, 2500);
//   //
//   //   // const int durationMs = 2000;
//   //
//   //   _controller.duration = Duration(milliseconds: durationMs,);
//   //
//   //   final double speedKmph = (distanceMeters / (durationMs / 1000.0)) * 3.6;
//   //
//   //   debugPrint(
//   //     "🎬 CAR ANIMATION\n"
//   //     "Distance: ${distanceMeters.toStringAsFixed(2)} m\n"
//   //     "Calculated Speed: ${speedKmph.toStringAsFixed(1)} km/h\n"
//   //     "Duration: ${durationMs} ms",
//   //   );
//   //
//   //   // ==========================================================
//   //   // New animation
//   //   //
//   //   // Current animated position se start hogi.
//   //   // ==========================================================
//   //
//   //   _positionAnimation = tween.animate(
//   //     CurvedAnimation(
//   //       parent: _controller,
//   //       curve: Curves.linear,
//   //     ),
//   //   );
//   //
//   //   // ==========================================================
//   //   // Continue animation
//   //   // ==========================================================
//   //
//   //   _controller.forward(from: 0.0);
//   // }
//
//
//
//   // ============================================================
//   // TOTAL PATH DISTANCE IN METERS
//   // ============================================================
//
//   @override
//   void didUpdateWidget(AnimatedCarMarker oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     final LatLng newGpsLocation = widget.driverLocation;
//
//     // ============================================================
//     // INITIAL POSITION
//     // ============================================================
//
//     if (_isInitialPlacement) {
//       _isInitialPlacement = false;
//
//       LatLng initialPosition = newGpsLocation;
//
//       // Snap to the active route (routePoints passed from parent Obx)
//       if (widget.routePoints.length >= 2) {
//         initialPosition = _snapToPolyline(
//           newGpsLocation,
//           widget.routePoints,
//         );
//
//         _smoothedBearing = _getRoadBearingAt(
//           initialPosition,
//           widget.routePoints,
//         );
//       }
//
//       _lastGpsPosition = newGpsLocation;
//       _lastGpsTimestamp = DateTime.now();
//
//       _positionAnimation = PolylineTween([
//         initialPosition,
//       ]).animate(_controller);
//
//       setState(() {});
//       return;
//     }
//
//     // ============================================================
//     // 🔁 ROUTE CHANGE DETECTION
//     //
//     // Jab driver apna route change kare (orange → purple, ya
//     // koi naya polyline aaye), car FORAN driver ki exact real
//     // location par aa jaye. Koi backward loop, koi lag nahi.
//     // ============================================================
//
//     final bool routeChanged =
//         widget.routePoints.length != oldWidget.routePoints.length ||
//             (widget.routePoints.isNotEmpty &&
//                 oldWidget.routePoints.isNotEmpty &&
//                 (widget.routePoints.first != oldWidget.routePoints.first ||
//                     widget.routePoints.last  != oldWidget.routePoints.last));
//
//     if (routeChanged) {
//       // Puri animation band karo — ghoomna band
//       _controller.stop();
//
//       // Driver ki exact GPS location lo — pehle wali snapped
//       // position se nahi chalein ge
//       LatLng snappedPos = newGpsLocation;
//       if (widget.routePoints.length >= 2) {
//         snappedPos = _snapToPolyline(newGpsLocation, widget.routePoints);
//         _smoothedBearing = _getRoadBearingAt(snappedPos, widget.routePoints);
//       }
//
//       // State reset karo taake agle update se fresh start ho
//       _lastGpsPosition          = newGpsLocation;
//       _lastGpsTimestamp         = DateTime.now();
//       _previousAnimatedPosition = snappedPos;
//       _isInitialPlacement       = false;
//
//       // Car ko exact position par rakh do — koi tween nahi
//       _positionAnimation =
//           PolylineTween([snappedPos]).animate(_controller);
//
//       setState(() {});
//       return;
//     }
//
//     // ============================================================
//     // GPS DISTANCE
//     // ============================================================
//
//     final LatLng? previousGps = _lastGpsPosition;
//
//     if (previousGps != null) {
//       final double gpsDistance = _distanceInMeters(
//         previousGps,
//         newGpsLocation,
//       );
//
//       debugPrint(
//         "🚗 GPS UPDATE\n"
//             "Distance: ${gpsDistance.toStringAsFixed(2)} meters",
//       );
//
//       if (gpsDistance < gpsMovementToleranceMeters) {
//         _lastGpsPosition = newGpsLocation;
//         return;
//       }
//     }
//
//     // ============================================================
//     // GPS INTERVAL
//     // ============================================================
//
//     final DateTime now = DateTime.now();
//
//     int gpsInterval = _smoothedGpsIntervalMs;
//
//     if (_lastGpsTimestamp != null) {
//       final int elapsedMs =
//           now.difference(_lastGpsTimestamp!).inMilliseconds;
//
//       if (elapsedMs >= 200 && elapsedMs <= 4000) {
//         gpsInterval = elapsedMs;
//       }
//     }
//
//     _lastGpsTimestamp = now;
//     _lastGpsPosition = newGpsLocation;
//
//     // ============================================================
//     // CURRENT CAR POSITION
//     //
//     // Animation ke beech mein ho to EXACT current position lo.
//     // ============================================================
//
//     LatLng startPosition = _positionAnimation.value;
//
//     // ============================================================
//     // ACTIVE ROUTE
//     //
//     // widget.routePoints is already the correct active route,
//     // chosen by parent Obx:
//     //   Phase 1 (driver → pickup) : driverToPickupPolyline (orange)
//     //   Phase 2 (pickup → dropoff): routePoints            (purple)
//     //
//     // Car MUST stay snapped on this route — no flying over objects.
//     // ============================================================
//
//     final List<LatLng> activeRoute = widget.routePoints;
//
//     if (activeRoute.length >= 2) {
//       startPosition = _snapToPolyline(
//         startPosition,
//         activeRoute,
//       );
//     }
//
//     // ============================================================
//     // NEW TARGET
//     // ============================================================
//
//     LatLng targetPosition = newGpsLocation;
//
//     if (activeRoute.length >= 2) {
//       targetPosition = _snapToPolyline(
//         newGpsLocation,
//         activeRoute,
//       );
//     }
//
//     // ============================================================
//     // DISTANCE
//     // ============================================================
//
//     final double distanceMeters = _distanceInMeters(
//       startPosition,
//       targetPosition,
//     );
//
//     if (distanceMeters <= 0.2) {
//       return;
//     }
//
//     // ============================================================
//     // BUILD ROUTE PATH (along the ACTIVE polyline, not straight line)
//     // ============================================================
//
//     final List<LatLng> path = _getPolylinePath(
//       startPosition,
//       targetPosition,
//       activeRoute,
//     );
//
//     if (path.length < 2) {
//       return;
//     }
//
//     // ============================================================
//     // CREATE NEW TWEEN
//     // ============================================================
//
//     final PolylineTween tween = PolylineTween(path);
//
//     // ============================================================
//     // IMPORTANT
//     //
//     // Animation duration GPS interval ke barabar.
//     // ============================================================
//
//     final int durationMs = gpsInterval.clamp(900, 1200);
//
//     _controller.duration = Duration(
//       milliseconds: durationMs,
//     );
//
//     _positionAnimation = tween.animate(
//       CurvedAnimation(
//         parent: _controller,
//         curve: Curves.linear,
//       ),
//     );
//
//     // ============================================================
//     // CONTINUOUS ANIMATION
//     //
//     // IMPORTANT:
//     // Har GPS update par animation restart karo from 0.
//     // startPosition already current animated position hai,
//     // isliye car smooth A→B→C→D chalti rahe gi bina ruke.
//     // ============================================================
//
//     _controller.forward(from: 0.0);
//   }
//
//
//   // ============================================================
//   // BEARING
//   // ============================================================
//
//   double _calculateBearing(
//       LatLng start,
//       LatLng end,
//       ) {
//     final double startLat =
//         start.latitude * math.pi / 180.0;
//
//     final double startLng =
//         start.longitude * math.pi / 180.0;
//
//     final double endLat =
//         end.latitude * math.pi / 180.0;
//
//     final double endLng =
//         end.longitude * math.pi / 180.0;
//
//     final double dLng =
//         endLng - startLng;
//
//     final double y =
//         math.sin(dLng) *
//             math.cos(endLat);
//
//     final double x =
//         math.cos(startLat) *
//             math.sin(endLat) -
//             math.sin(startLat) *
//                 math.cos(endLat) *
//                 math.cos(dLng);
//
//     final double bearing =
//         math.atan2(y, x) *
//             180.0 /
//             math.pi;
//
//     return (bearing + 360.0) % 360.0;
//   }
//
//   // ============================================================
//   // DISPOSE
//   // ============================================================
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, child) {
//         final LatLng currentPosition =
//             _positionAnimation.value;
//
//         // ======================================================
//         // SMOOTH BEARING
//         // ======================================================
//
//         if (_previousAnimatedPosition != null) {
//           final double latDiff =
//               currentPosition.latitude -
//                   _previousAnimatedPosition!.latitude;
//
//           final double lngDiff =
//               currentPosition.longitude -
//                   _previousAnimatedPosition!.longitude;
//
//           final double movement =
//               latDiff * latDiff +
//                   lngDiff * lngDiff;
//
//           if (movement > 0.000000000001) {
//             final double targetBearing =
//             _calculateBearing(
//               _previousAnimatedPosition!,
//               currentPosition,
//             );
//
//             double delta =
//                 (targetBearing - _smoothedBearing) %
//                     360.0;
//
//             if (delta > 180.0) {
//               delta -= 360.0;
//             } else if (delta < -180.0) {
//               delta += 360.0;
//             }
//
//             // =================================================
//             // Smooth turning (tracks road curves promptly)
//             // =================================================
//
//             _smoothedBearing =
//                 (_smoothedBearing +
//                     delta * 0.35) %
//                     360.0;
//           }
//         } else if (widget.routePoints.length >= 2) {
//           // If still / not moving, keep car face aligned with the road segment
//           _smoothedBearing = _getRoadBearingAt(currentPosition, widget.routePoints);
//         }
//
//         _previousAnimatedPosition =
//             currentPosition;
//
//         // ======================================================
//         // CAR MARKER
//         // ======================================================
//
//         return MarkerLayer(
//           markers: [
//             Marker(
//               point: currentPosition,
//               width: 40,
//               height: 40,
//               child: Transform.rotate(
//                 angle:
//                 _smoothedBearing *
//                     math.pi /
//                     180.0,
//                 child: Image.asset(
//                   'assets/images/car_map.png',
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
//
//
// // ============================================================================
// // POLYLINE TWEEN
// // ============================================================================
//
// class PolylineTween extends Tween<LatLng> {
//   final List<LatLng> path;
//   final List<double> distances;
//   final double totalDistance;
//
//   PolylineTween(this.path)
//       : distances = [],
//         totalDistance =
//         _calculatePathDistances(path),
//         super(
//         begin: path.isNotEmpty
//             ? path.first
//             : const LatLng(0, 0),
//         end: path.isNotEmpty
//             ? path.last
//             : const LatLng(0, 0),
//       ) {
//     if (path.isNotEmpty) {
//       double currentDistance = 0.0;
//
//       distances.add(0.0);
//
//       for (int i = 0;
//       i < path.length - 1;
//       i++) {
//         currentDistance +=
//             _calculateDistance(
//               path[i],
//               path[i + 1],
//             );
//
//         distances.add(currentDistance);
//       }
//     }
//   }
//
//   static double _calculatePathDistances(
//       List<LatLng> points,
//       ) {
//     if (points.length < 2) {
//       return 0.0;
//     }
//
//     double total = 0.0;
//
//     for (int i = 0;
//     i < points.length - 1;
//     i++) {
//       total += _calculateDistance(
//         points[i],
//         points[i + 1],
//       );
//     }
//
//     return total;
//   }
//
//   static double _calculateDistance(
//       LatLng p1,
//       LatLng p2,
//       ) {
//     final double dLat =
//         p1.latitude - p2.latitude;
//
//     final double dLng =
//         p1.longitude - p2.longitude;
//
//     return math.sqrt(
//       dLat * dLat +
//           dLng * dLng,
//     );
//   }
//
//   @override
//   LatLng lerp(double t) {
//     if (path.isEmpty) {
//       return end!;
//     }
//
//     if (totalDistance == 0.0) {
//       return end!;
//     }
//
//     if (t <= 0.0) {
//       return path.first;
//     }
//
//     if (t >= 1.0) {
//       return path.last;
//     }
//
//     final double targetDistance =
//         totalDistance * t;
//
//     for (int i = 0;
//     i < path.length - 1;
//     i++) {
//       if (targetDistance <=
//           distances[i + 1]) {
//         final double segmentDistance =
//             distances[i + 1] -
//                 distances[i];
//
//         final double segmentT =
//         segmentDistance == 0.0
//             ? 0.0
//             : (targetDistance -
//             distances[i]) /
//             segmentDistance;
//
//         return LatLng(
//           path[i].latitude +
//               (path[i + 1].latitude -
//                   path[i].latitude) *
//                   segmentT,
//           path[i].longitude +
//               (path[i + 1].longitude -
//                   path[i].longitude) *
//                   segmentT,
//         );
//       }
//     }
//
//     return path.last;
//   }
// }
//
//
//
// // ============================================================================
// // GET POLYLINE PATH
// // ============================================================================
//
// List<LatLng> _getPolylinePath(
//     LatLng start,
//     LatLng end,
//     List<LatLng> polyline,
//     )
// {
//   if (polyline.isEmpty) {
//     return [start, end];
//   }
//
//   if (polyline.length == 1) {
//     return [start, polyline.first, end];
//   }
//
//   final int startIndex = _getSegmentIndex(start, polyline);
//   final int endIndex   = _getSegmentIndex(end, polyline);
//
//   final LatLng snappedStart = _snapToPolyline(start, polyline);
//   final LatLng snappedEnd   = _snapToPolyline(end, polyline);
//
//   final List<LatLng> path = [snappedStart];
//
//   if (startIndex < endIndex) {
//     // ✅ Forward motion: follow every curve along the polyline
//     for (int i = startIndex + 1; i <= endIndex; i++) {
//       path.add(polyline[i]);
//     }
//   } else if (startIndex == endIndex) {
//     // ✅ Same segment: just go straight within that segment (already snapped)
//     // Nothing extra needed — snappedStart → snappedEnd is fine
//   } else {
//     // ✅ GPS noise / backward: instead of flying straight,
//     // follow polyline forward from endIndex back to startIndex
//     // (take the shorter forward remaining path)
//     for (int i = endIndex + 1; i <= startIndex; i++) {
//       path.add(polyline[i]);
//     }
//   }
//
//   path.add(snappedEnd);
//
//   return path;
// }
//
//
// // ============================================================================
// // GET SEGMENT INDEX
// // ============================================================================
//
// int _getSegmentIndex(
//     LatLng point,
//     List<LatLng> polyline,
//     )
// {
//   if (polyline.length < 2) {
//     return 0;
//   }
//
//   double minDistance = double.infinity;
//   int closestSegment = 0;
//
//   for (int i = 0; i < polyline.length - 1; i++) {
//     final LatLng projected = _projectPointOnSegment(
//       point,
//       polyline[i],
//       polyline[i + 1],
//     );
//
//     final double distance = _calculateDistanceSquared(
//       point,
//       projected,
//     );
//
//     if (distance < minDistance) {
//       minDistance = distance;
//       closestSegment = i;
//     }
//   }
//
//   return closestSegment;
// }
//
//
// // ============================================================================
// // SNAP POINT TO POLYLINE
// // ============================================================================
//
// LatLng _snapToPolyline(
//     LatLng point,
//     List<LatLng> polyline,
//     )
// {
//   if (polyline.isEmpty) {
//     return point;
//   }
//
//   if (polyline.length == 1) {
//     return polyline.first;
//   }
//
//   double minDistance = double.infinity;
//   LatLng closestPoint = polyline.first;
//
//   for (int i = 0; i < polyline.length - 1; i++) {
//     final LatLng start = polyline[i];
//     final LatLng end = polyline[i + 1];
//
//     final LatLng projected = _projectPointOnSegment(
//       point,
//       start,
//       end,
//     );
//
//     final double distance = _calculateDistanceSquared(
//       point,
//       projected,
//     );
//
//     if (distance < minDistance) {
//       minDistance = distance;
//       closestPoint = projected;
//     }
//   }
//
//   return closestPoint;
// }
//
//
// // ============================================================================
// // PROJECT POINT ON SEGMENT
// // ============================================================================
//
// LatLng _projectPointOnSegment(
//     LatLng p,
//     LatLng v,
//     LatLng w,
//     )
// {
//   final double l2 =
//   _calculateDistanceSquared(
//     v,
//     w,
//   );
//
//   if (l2 == 0.0) {
//     return v;
//   }
//
//   final double t =
//       ((p.latitude - v.latitude) *
//           (w.latitude -
//               v.latitude) +
//           (p.longitude - v.longitude) *
//               (w.longitude -
//                   v.longitude)) /
//           l2;
//
//   final double tClamped =
//   math.max(
//     0.0,
//     math.min(
//       1.0,
//       t,
//     ),
//   );
//
//   return LatLng(
//     v.latitude +
//         tClamped *
//             (w.latitude -
//                 v.latitude),
//     v.longitude +
//         tClamped *
//             (w.longitude -
//                 v.longitude),
//   );
// }
//
//
// // ============================================================================
// // DISTANCE SQUARED
// // ============================================================================
//
// double _calculateDistanceSquared(
//     LatLng p1,
//     LatLng p2,
//     )
// {
//   final double dLat =
//       p1.latitude -
//           p2.latitude;
//
//   final double dLng =
//       p1.longitude -
//           p2.longitude;
//
//   return dLat * dLat +
//       dLng * dLng;
// }
//
//
// // ============================================================================
// // DISTANCE IN METERS (Haversine formula)
// // ============================================================================
//
// double _distanceInMeters(
//     LatLng a,
//     LatLng b,
//     ) {
//   const double earthRadius = 6371000.0;
//
//   final double lat1 = a.latitude * math.pi / 180.0;
//   final double lat2 = b.latitude * math.pi / 180.0;
//   final double deltaLat = (b.latitude - a.latitude) * math.pi / 180.0;
//   final double deltaLng = (b.longitude - a.longitude) * math.pi / 180.0;
//
//   final double h = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
//       math.cos(lat1) * math.cos(lat2) * math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
//
//   final double c = 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
//
//   return earthRadius * c;
// }

import 'dart:math' as math;
import 'package:customer/view/textstyle/apptextstyle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../../controller/home/home_controller.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // final SwapController c = Get.put(SwapController());
  final c = Get.isRegistered<SwapController>()
      ? Get.find<SwapController>()
      : Get.put(SwapController());


  final MapController mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SwapController>(
      id: "map",
      builder: (c) {
        if (c.selectedPickUPLat == 0.0 ||
            c.selectedPickUPLon == 0.0 ||
            c.selectedDropLat == 0.0 ||
            c.selectedDropLon == 0.0) {
          return Center(
            child: Text(
              "Select Pickup and Drop to view map",
              textAlign: TextAlign.center,
              maxLines: 2,
              style: AppTextStyles.heading(),
            ),
          );
        }

        // final pickupLatLng =  LatLng(c.selectedPickUPLat, c.selectedPickUPLon);
        // final dropLatLng =  LatLng(c.selectedDropLat, c.selectedDropLon);

        // // Optional: approximate fit bounds
        // if (c.routePoints.isNotEmpty) {
        //   WidgetsBinding.instance.addPostFrameCallback((_) {
        //     mapController.move(
        //       LatLng(
        //         (c.routePoints.first.latitude +
        //             c.routePoints.last.latitude) /
        //             2,
        //         (c.routePoints.first.longitude +
        //
        //             c.routePoints.last.longitude) /
        //             2,
        //       ),
        //       9, // zoom level, adjust as needed
        //     );
        //   });
        // }

        if (c.isMapReady && c.routePoints.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final bounds = LatLngBounds.fromPoints(c.routePoints);

            mapController.fitCamera(
              CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(60),
              ),
            );
          });
        }

        final pickupLatLng = LatLng(c.selectedPickUPLat, c.selectedPickUPLon);
        final dropLatLng = LatLng(c.selectedDropLat, c.selectedDropLon);

        /// 🔥 AUTO FIT PICKUP + DROP + ROUTE
        if (c.isMapReady) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final List<LatLng> points = [];

            points.add(pickupLatLng);
            points.add(dropLatLng);

            if (c.routePoints.isNotEmpty) {
              points.addAll(c.routePoints);
            }

            // 🚗 Keep the driver's car inside the visible area
            if (c.driverLat.value != 0.0 && c.driverLng.value != 0.0) {
              points.add(LatLng(c.driverLat.value, c.driverLng.value));
            }

            final bounds = LatLngBounds.fromPoints(points);

            mapController.fitCamera(
              CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(60),
              ),
            );
            c.hasFittedMap = true; // 🔥 important
          });
        }

        return FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: LatLng(
              (pickupLatLng.latitude + dropLatLng.latitude) / 2,
              (pickupLatLng.longitude + dropLatLng.longitude) / 2,
            ),
            initialZoom: 8,

            onMapReady: () {
              c.isMapReady = true;

              // 🔥 ONLY ONCE
              if (!c.hasFittedMap && c.routePoints.isNotEmpty) {
                Future.delayed(Duration(milliseconds: 300), () {
                  final points = [
                    pickupLatLng,
                    dropLatLng,
                    ...c.routePoints,
                  ];

                  mapController.fitCamera(
                    CameraFit.bounds(
                      bounds: LatLngBounds.fromPoints(points),
                      padding: const EdgeInsets.all(60),
                    ),
                  );

                  c.hasFittedMap = true;
                });
              }

              c.update(["map"]);
            },
          ),


          // mapController: mapController,
          // options: MapOptions(
          //   initialCenter: LatLng(
          //     (pickupLatLng.latitude + dropLatLng.latitude) / 2,
          //     (pickupLatLng.longitude + dropLatLng.longitude) / 2,
          //   ),
          //   initialZoom: 8,
          //   //
          //   onMapReady: () {
          //     c.isMapReady = true;
          //     c.update(["map"]);
          //   },
          //   //
          // ),
          children: [
            TileLayer(
              urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
              subdomains: const ['a', 'b', 'c'],
              userAgentPackageName: 'com.example.customer',
              maxZoom: 19,
            ),

            /// Polyline (Dynamically trims behind driver as driver moves towards drop off)
            // Obx(() {
            //   if (c.routePoints.isEmpty) return const SizedBox();
            //
            //   List<LatLng> activeRoute = [];
            //   if (c.driverRoutePoints.isNotEmpty) {
            //     activeRoute.addAll(c.driverRoutePoints);
            //   }
            //   activeRoute.addAll(c.routePoints);
            //
            //   List<LatLng> displayPoints = activeRoute;
            //
            //   if (c.driverLat.value != 0.0 && c.driverLng.value != 0.0) {
            //     LatLng driverPos = LatLng(c.driverLat.value, c.driverLng.value);
            //    // displayPoints = _getRemainingPolyline(driverPos, activeRoute);
            //   }
            //
            //   if (displayPoints.length < 2) return const SizedBox();
            //
            //   return PolylineLayer(
            //     polylines: [
            //       Polyline(
            //         points: displayPoints,
            //         strokeWidth: 4,
            //         color: Colors.deepPurpleAccent,
            //       ),
            //     ],
            //   );
            // }),

            /// ===================================================  ROUTE POLYLINES
            ///  - Pickup -> Drop-off : BLUE, always visible
            ///      (after pickup it trims behind the car)
            ///  - Car -> Pickup      : ORANGE, drawn on top until the passenger
            ///      is picked up, trims behind the car
            Obx(() {
              final bool tracking =
                  c.driverLat.value != 0.0 && c.driverLng.value != 0.0;
              final bool reachedPickup = c.hasReachedPickup.value;
              final List<LatLng> toPickup = c.driverToPickupPolyline.toList();
              final List<LatLng> toDrop = c.driverToDropoffPolyline.toList();

              final List<Polyline> lines = [];

              // 🔵 Pickup -> Drop-off
              List<LatLng> dropRoute = List<LatLng>.from(c.routePoints);
              if (tracking && reachedPickup && toDrop.length >= 2) {
                dropRoute = toDrop; // trimmed behind the car
              }
              if (dropRoute.length >= 2) {
                lines.add(Polyline(
                  points: dropRoute,
                  strokeWidth: 5,
                  color: Colors.blue,
                ));
              }

              // 🟠 Car -> Pickup (only until the passenger is picked up)
              if (tracking && !reachedPickup && toPickup.length >= 2) {
                lines.add(Polyline(
                  points: toPickup,
                  strokeWidth: 5,
                  color: Colors.orange,
                ));
              }

              if (lines.isEmpty) return const SizedBox.shrink();
              return PolylineLayer(polylines: lines);
            }),


            MarkerLayer(
              markers: [


                ///=======================================================   Pick up Marker
                // Pickup
                Marker(
                  point: pickupLatLng,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.green,
                    size: 40,
                  ),
                ),

                ///                                                                      VIA 1
                if (c.showVia1.value && c.via1Lat != 0.0 && c.via1Lon != 0.0)
                  Marker(
                    point: LatLng(c.via1Lat, c.via1Lon),
                    width: 80,
                    height: 70,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.blue,
                      size: 30,
                    ),
                  ),

                ///                                                                   VIA 2
                if (c.showVia2.value && c.via2Lat != 0.0 && c.via2Lon != 0.0)
                  Marker(
                    point: LatLng(c.via2Lat, c.via2Lon),
                    width: 80,
                    height: 70,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.blue,
                      size: 30,
                    ),
                  ),

                ///                                                            Drop Off marker
                Marker(
                  point: dropLatLng,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 40,
                  ),
                ),

                // ///=================================================    Driver tracker marker
                // ///
                // if (c.driverLat.value != 0.0 &&
                //     c.driverLng.value != 0.0)
                //   Marker(
                //     point: LatLng(
                //       c.driverLat.value,
                //       c.driverLng.value,
                //     ),
                //     width: 50,
                //     height: 50,
                //     child: const Icon(
                //       Icons.local_taxi,
                //       color: Colors.black,
                //       size: 40,
                //     ),
                //   ),
              ],
            ),

            ///============================================ >>>>>>>>>  Driver car (assets/images/car_map.png)
            /// Shown at the driver's lat/lng; updated whenever driver data arrives
            /// (_hitDriverApi polling or socket -> animateDriverTo).
            Obx(() {
              if (c.driverLat.value == 0.0 || c.driverLng.value == 0.0) {
                return const SizedBox.shrink();
              }

              // Naya lat/lng aane par car jump nahi karti, smoothly glide karti hai
              return SmoothCarMarker(
                target: LatLng(c.driverLat.value, c.driverLng.value),
                bearing: c.driverBearing.value,
                onFrame: (pos) => c.onCarAnimationFrame(pos),
              );
            }),

            ///============================================ >>>>>>>>>  Driver tracking car (old)
            // Obx(() {
            //   if (c.driverLat.value == 0.0) return const SizedBox();
            //
            //   LatLng targetLatLng = LatLng(c.driverLat.value, c.driverLng.value);
            //
            //   List<LatLng> activeRoute = [];
            //   if (c.driverRoutePoints.isNotEmpty) {
            //     activeRoute.addAll(c.driverRoutePoints);
            //   }
            //   if (c.routePoints.isNotEmpty) {
            //     activeRoute.addAll(c.routePoints);
            //   }
            //
            //   if (activeRoute.isNotEmpty) {
            //      targetLatLng = _snapToPolyline(targetLatLng, activeRoute);
            //   }
            //
            //   return AnimatedCarMarker(
            //     driverLocation: targetLatLng,
            //     routePoints: activeRoute,
            //     mapController: mapController,
            //   );
            // }),

            ///                                                       DISTANCE LABEL ON TOP RIGHT
            if (c.routeCenterPoint != null)
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  width: 100,
                  height: 50,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                  child: Text(
                    "${c.totalRouteDistanceMiles.toStringAsFixed(2)} miles "
                        "\n ${c.estimatedTimeText}",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.small(size: 10),
                  ),
                ),
              ),

            Positioned(
              bottom: 20,
              right: 15,
              child: FloatingActionButton(
                mini: true,
                backgroundColor: Colors.blueGrey,
                onPressed: () {
                  mapController.fitCamera(
                    CameraFit.bounds(
                      bounds: LatLngBounds.fromPoints([
                        pickupLatLng,
                        dropLatLng,
                      ]),
                      padding: const EdgeInsets.all(70),
                    ),
                  );
                  // if (c.driverLat.value != 0.0 &&
                  //     c.driverLng.value != 0.0) {
                  //
                  //   mapController.move(
                  //     LatLng(c.driverLat.value, c.driverLng.value),
                  //     18,
                  //   );
                  // } else {
                  //   mapController.fitCamera(
                  //     CameraFit.bounds(
                  //       bounds: LatLngBounds.fromPoints([
                  //         pickupLatLng,
                  //         dropLatLng,
                  //       ]),
                  //       padding: const EdgeInsets.all(70),
                  //     ),
                  //   );
                  // }
                },
                // onPressed: () {
                //   final points = <LatLng>[
                //     pickupLatLng,
                //     dropLatLng,
                //     ...c.routePoints,
                //   ];
                //
                //   mapController.fitCamera(
                //     CameraFit.bounds(
                //       bounds: LatLngBounds.fromPoints(points),
                //       padding: const EdgeInsets.all(70),
                //     ),
                //   );
                // },
                child: const Icon(
                  Icons.center_focus_strong_rounded,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

}

/// Car marker jo naye GPS point tak smoothly (linear tween) chalta hai.
/// Duration = pichle do updates ke darmiyan ka waqt (0.6s - 3s), taake car
/// agla update aane tak chalti rahe aur ruk-ruk kar na chale.
class SmoothCarMarker extends StatefulWidget {
  final LatLng target;
  final double bearing; // radians
  final void Function(LatLng position)? onFrame;

  const SmoothCarMarker({
    super.key,
    required this.target,
    required this.bearing,
    this.onFrame,
  });

  @override
  State<SmoothCarMarker> createState() => _SmoothCarMarkerState();
}

class _SmoothCarMarkerState extends State<SmoothCarMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late LatLng _from;
  late LatLng _to;
  late double _fromBearing;
  late double _toBearing;
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _from = _to = widget.target;
    _fromBearing = _toBearing = widget.bearing;
    _anim = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..addListener(_notifyFrame);
    _anim.value = 1.0;
  }

  LatLng get _currentPos => LatLng(
        _from.latitude + (_to.latitude - _from.latitude) * _anim.value,
        _from.longitude + (_to.longitude - _from.longitude) * _anim.value,
      );

  double get _currentBearing {
    // shortest rotation (-pi..pi) taake 350deg -> 10deg ghoom ke na jaye
    double diff = (_toBearing - _fromBearing) % (2 * math.pi);
    if (diff > math.pi) diff -= 2 * math.pi;
    if (diff < -math.pi) diff += 2 * math.pi;
    return _fromBearing + diff * _anim.value;
  }

  // Polyline trim ko ~8 fps tak limit (har frame par nahi)
  DateTime _lastNotify = DateTime.fromMillisecondsSinceEpoch(0);
  void _notifyFrame() {
    final now = DateTime.now();
    if (now.difference(_lastNotify).inMilliseconds < 120) return;
    _lastNotify = now;

    // Listener build ke dauran bhi fire ho sakta hai (forward() in didUpdateWidget)
    // -> Rx lists ko build phase mein na chhedo, frame ke baad update karo.
    if (_framePending) return;
    _framePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _framePending = false;
      if (!mounted) return;
      widget.onFrame?.call(_currentPos);
    });
  }

  bool _framePending = false;

  @override
  void didUpdateWidget(SmoothCarMarker old) {
    super.didUpdateWidget(old);
    if (widget.target == _to && widget.bearing == _toBearing) return;

    final now = DateTime.now();
    final int ms = now.difference(_lastUpdate).inMilliseconds.clamp(600, 3000);
    _lastUpdate = now;

    // Jahan car abhi dikh rahi hai wahin se agle point ki taraf chalo
    _from = _currentPos;
    _fromBearing = _currentBearing;
    _to = widget.target;
    _toBearing = widget.bearing;

    _anim.duration = Duration(milliseconds: ms);
    _anim.forward(from: 0.0);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return MarkerLayer(
          markers: [
            Marker(
              point: _currentPos,
              width: 46,
              height: 46,
              child: Transform.rotate(
                angle: _currentBearing,
                child: Image.asset(
                  'assets/images/car_map.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
