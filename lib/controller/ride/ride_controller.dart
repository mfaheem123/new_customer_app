import 'dart:async';
import 'dart:io';
import 'package:bot_toast/bot_toast.dart';
import 'package:customer/routes/route_names.dart';
import 'package:customer/view/rides/model/booking_get_by_id/booking_get_model.dart'
    hide VehicleType;
import 'package:dio/dio.dart';
import 'package:dio/src/response.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:get/get.dart' hide FormData, Response;
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../view/widgets/color.dart';
import '../../view/profile/controller/profile_controller.dart';
import '../../view/rides/model/get_driver_by_id/driver_detail_model.dart'
    hide VehicleType;
import '../../view/rides/model/ride_model/get_vehicle_model.dart';
import '../../api_servies/api_servies.dart';
import '../home/home_controller.dart';
import 'dart:convert';
import 'package:customer/api_servies/session.dart';
import 'package:customer/constant/socket_constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class RideController extends GetxController {
  final swapController = Get.isRegistered<SwapController>()
      ? Get.find<SwapController>()
      : Get.put(SwapController());

  final profileController = Get.isRegistered<profileModelController>()
      ? Get.find<profileModelController>()
      : Get.put(profileModelController());

  // child seat
  final RxInt childrenCount = 0.obs;
  final TextEditingController ageController = TextEditingController();
  var childSeat = "";

  void saveChildSeat(BuildContext context) {
    final age = ageController.text.trim();
    final count = childrenCount.value;

    if (count > 0) {
      childSeat = jsonEncode([
        {
          "child": count.toString(),
          "age": age,
        }
      ]);
    } else {
      childSeat = "";
    }

    Get.back();
    print("child_seat param payload: $childSeat");
  }




  // driver notes
  TextEditingController noteController = TextEditingController();
  var driverNote = "";

  void drivernoteText(BuildContext context) {
    driverNote = noteController.text.trim();
    Get.back(result: driverNote);
    noteController.clear();
    print("Driver Note: $driverNote");
  }

  bool isFromHistory = false;

  GetVehicleModel? vehicleData;
  bool loading = false;

  RxInt selectedIndex = (0).obs;
  RxInt selectedVehicleId = 0.obs;
  RxInt selectedPassengers = 0.obs;
  String bookingId = "0";

  /// Item select (index + ID + passengers)
  void selectItem(int index) {
    selectedIndex.value = index;
    setSelectedVehicleId(index);
    update(); // UI refresh
  }

  /// Vehicle ID & passengers get function
  void setSelectedVehicleId(int index) {
    final vehicle = vehicleData?.vehicleTypes?[index];

    if (vehicle != null) {
      if (vehicle.id != null) selectedVehicleId.value = vehicle.id!;
      if (vehicle.passengers != null) {
        selectedPassengers.value = vehicle.passengers!;
      }
    }
  }

  List<VehicleType> get vehicles => vehicleData?.vehicleTypes ?? [];

  ///  API call
  Future<void> getVehicleTypes() async {
    loading = true;
    update();

    var response = await ApiService.get(
        "vehicle-type/get",
        auth: true,
        isProgressShow: false,
        sendCompanyId: true
    );

    if (response != null && response.statusCode == 200) {
      vehicleData = GetVehicleModel.fromJson(response.data);
      // ✅ DIRECT DATA CHECK (best way)
      if (vehicleData?.vehicleTypes != null &&
          vehicleData!.vehicleTypes!.isNotEmpty) {
        selectItem(0); // 👉 auto select first item
      }
    }

    loading = false;
    update();
  }

  ///==========   estimated fare calculation
  Map<int, double> vehicleFareMap = {};
  bool fareLoading = false;

  Future<void> calculateFareAllVehiclesApi() async {
    fareLoading = true;
    update();

    Map<String, dynamic> dataMap = {
      "miles": swapController.totalRouteDistanceMiles,
      "pickup_date": DateFormat('yyyy-M-d').format(DateTime.now()),
      "pickup_time": DateFormat('HH:mm').format(DateTime.now()),
      "pickup": swapController.pickUp.text,
      "dropoff": swapController.dropOff.text,
      "journey_type_id": 1,
      "pickup_latitude": swapController.selectedPickUPLat,
      "pickup_longitude": swapController.selectedPickUPLon,
    };

    FormData formData = FormData.fromMap(dataMap);

    Response<dynamic>? response = await ApiService.post(
        formData,
        "fares/calculate-fare-all-vehicles",
        multiPart: true,
        auth: true,
        isProgressShow: true,
        sendCompanyId: true
    );

    if (response != null && response.statusCode == 200) {
      final res = response.data;

      vehicleFareMap.clear();

      for (var item in res["data"]) {
        vehicleFareMap[item["vehicle_type_id"]] = (item["total_fare"] as num)
            .toDouble();
      }
    }

    fareLoading = false;
    update();
  }

  ///===============================================================================================  Schedule Working

  // ----------------- Date & Time -----------------
  var selectedDate = DateTime.now().obs;
  var selectedTime = TimeOfDay.now().obs;

  // Track which quick-time button is selected ("ASAP", "15 min", "30 min")
  var selectedTimeOption = 'ASAP'.obs;

  // ----------------- Pick Date -----------------
  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      selectedTimeOption.value = ''; // clear highlight when user picks manually
    }
  }

  // ----------------- Pick Time -----------------
  Future<void> pickTime(BuildContext context) async {
    int hour = selectedTime.value.hour;
    int minute = selectedTime.value.minute;

    const Color backgroundColor = Color(0xFF0F172A);
    const Color cardColor = Color(0xFF1E293B);
    const Color accentColor = Color(0xFFF59E0B);

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            height: 470,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: const BoxDecoration(
              // color: backgroundColor,
              color:CustomColor.Container_Colors,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(35),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),

                /// Drag Handle
                Container(
                  width: 55,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),

                // const SizedBox(height: 25),

                // /// Time Icon
                // Container(
                //   height: 75,
                //   width: 75,
                //   decoration: BoxDecoration(
                //     shape: BoxShape.circle,
                //     color: accentColor.withOpacity(.15),
                //     border: Border.all(
                //       color: accentColor.withOpacity(.35),
                //     ),
                //   ),
                //   child: const Icon(
                //     Icons.access_time_filled_rounded,
                //     color: accentColor,
                //     size: 38,
                //   ),
                // ),

                const SizedBox(height: 18),

                const Text(
                  "Schedule Pickup",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .4,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Choose your preferred pickup time",
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 28),

                /// Picker Card
                Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white10,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.35),
                        blurRadius: 25,
                        offset: const Offset(0, 15),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoPicker(
                          backgroundColor: Colors.transparent,
                          itemExtent: 50,
                          scrollController: FixedExtentScrollController(
                            initialItem: hour,
                          ),
                          selectionOverlay: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(.12),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accentColor.withOpacity(.45),
                              ),
                            ),
                          ),
                          onSelectedItemChanged: (value) {
                            setState(() => hour = value);
                          },
                          children: List.generate(
                            24,
                                (index) => Center(
                              child: Text(
                                index.toString().padLeft(2, "0"),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const Text(
                        ":",
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Expanded(
                        child: CupertinoPicker(
                          backgroundColor: Colors.transparent,
                          itemExtent: 50,
                          scrollController: FixedExtentScrollController(
                            initialItem: minute,
                          ),
                          selectionOverlay: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(.12),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accentColor.withOpacity(.45),
                              ),
                            ),
                          ),
                          onSelectedItemChanged: (value) {
                            setState(() => minute = value);
                          },
                          children: List.generate(
                            60,
                                (index) => Center(
                              child: Text(
                                index.toString().padLeft(2, "0"),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                //const Spacer(),
                SizedBox(height: 25,),

                SizedBox(
                  width: 250,
                  height: 58,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CustomColor.Button_background_Color,
                      foregroundColor: CustomColor.textColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      selectedTime.value = TimeOfDay(
                        hour: hour,
                        minute: minute,
                      );

                      selectedTimeOption.value = "";

                      Get.back();
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_rounded),
                        SizedBox(width: 10),
                        Text(
                          "Confirm Pickup Time",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }
  // Future<void> pickTime(BuildContext context) async {
  //   final TimeOfDay? picked = await showTimePicker(
  //     context: context,
  //     initialTime: selectedTime.value,
  //
  //     builder: (BuildContext context, Widget? child) {
  //       return MediaQuery(
  //         data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
  //         child: child!,
  //       );
  //     },
  //
  //   );
  //
  //   if (picked != null && picked != selectedTime.value) {
  //     selectedTime.value = picked;
  //     selectedTimeOption.value = '';
  //   }
  // }

  // ----------------- Add Minutes (15 / 30) -----------------

  void addMinutes(int minutesToAdd) {
    final now = DateTime.now(); // 👈 ALWAYS current time

    final newTime = now.add(Duration(minutes: minutesToAdd));

    selectedDate.value = DateTime(newTime.year, newTime.month, newTime.day);

    selectedTime.value = TimeOfDay(hour: newTime.hour, minute: newTime.minute);

    selectedTimeOption.value = "$minutesToAdd min"; // highlight selected

    print("CURRENT TIME: ${DateFormat('HH:mm').format(now)}");
    print("UPDATED TIME: ${DateFormat('HH:mm').format(newTime)}");
  }

  //   void addMinutes(int minutesToAdd) {
  //     final now = DateTime.now();
  //     final newTime = now.add(Duration(minutes: minutesToAdd));
  //     final dateTime = DateTime(
  //       now.year,
  //       now.month,
  //       now.day,
  //       selectedTime.value.hour,
  //       selectedTime.value.minute,
  //     );
  //
  //
  //     selectedTime.value = TimeOfDay(hour: newTime.hour, minute: newTime.minute);
  //
  //     selectedTimeOption.value = "$minutesToAdd min"; // highlight selected
  //   }

  // ----------------- Set ASAP (Current Time) -----------------

  void setASAP() {
    selectedTime.value = TimeOfDay.now();
    selectedTimeOption.value = "ASAP"; // highlight ASAP
  }

  // ----------------- Format for Display -----------------
  String formattedTime24() {
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.value.hour,
      selectedTime.value.minute,
    );
    return DateFormat('HH:mm').format(dt); // 24-hour format
  }

  ///================================================= ========================== =============                         API WORKING

  String get getDate {
    return DateFormat('yyyy-M-d').format(selectedDate.value);
  }

  String get getTime {
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.value.hour,
      selectedTime.value.minute,
    );

    return DateFormat('HH:mm').format(dt); // 24-hour time
  }

  List<Map<String, dynamic>> viaPointsList = [];

  /// ============================== VIA Points Handling ==============================

  void prepareViaPoints() {
    viaPointsList.clear();

    final profileName = "${profileController.profileData!.customer!.name}";
    //  final profileName = "Mark";
    final profileMobile = profileController.profileData!.customer!.mobile;
    // final profileMobile ="123467839";

    // VIA 1
    if (swapController.viaController1.text.isNotEmpty) {
      viaPointsList.add(<String, dynamic>{
        "viapoint": swapController.viaController1.text,
        "name": profileName,
        "mobile": profileMobile,
        "arrived": null,
        "passenger_on_board": null,
        "active": false,
        "latitude": swapController.via1Lat,
        "longitude": swapController.via1Lon,
      });
    }
    // VIA 2
    if (swapController.viaController2.text.isNotEmpty) {
      viaPointsList.add({
        "viapoint": swapController.viaController2.text,
        "name": profileName,
        "mobile": profileMobile,
        "arrived": null,
        "passenger_on_board": null,
        "active": false,
        "latitude": swapController.via2Lat,
        "longitude": swapController.via2Lon,
      });
    }
  }

  Future<void> getBookingApi() async {
    prepareViaPoints();

    // 1. ViaPoints ka structure manually set karein taake nulls mehfooz rahein
    List<Map<String, dynamic>> finalViaPoints = viaPointsList.map((via) {
      return {
        "viapoint": via["viapoint"],
        "name": via["name"],
        "mobile": via["mobile"],
        "arrived": null, // Strict null
        "passenger_on_board": null, // Strict null
        "active": via["active"] ?? false,
        "latitude": via["latitude"],
        "longitude": via["longitude"],
      };
    }).toList();

    // 2. FormData banayein

    Map<String, dynamic> dataMap = {
      "pickup": swapController.pickUp.text,
      "pickup_latitude": '24.910025355389685',
      "pickup_longitude": '67.10614159505751',
      "dropoff_latitude": '24.828756166927572',
      "dropoff_longitude": '67.1460818425031',
      // "pickup_latitude": swapController.selectedPickUPLat,
      // "pickup_longitude": swapController.selectedPickUPLon,
      // "dropoff_latitude": swapController.selectedDropLat,
      // "dropoff_longitude": swapController.selectedDropLon,
      "pickup_door_number": driverNote,
      "dropoff_door_number": "",
      "dropoff": swapController.dropOff.text,

      "name": "${profileController.profileData!.customer!.name}",
      "email": profileController.profileData!.customer!.email,
      "mobile": profileController.profileData!.customer!.mobile,
      "telephone": profileController.profileData!.customer!.mobile,
      "pickup_date": getDate,
      "pickup_time": getTime,
      "journey_type_id": 1,
      "sms": true,
      "passengers": selectedPassengers,
      "luggages": 1,
      "hand_luggages": 1,
      "payment_type_id": 1,
      "vehicle_type_id": selectedVehicleId,
      "eta": swapController.estimatedTimeText,
      "miles": swapController.totalRouteDistanceMiles,
      "booking_status_id": 1,
      "booking_type_id": 1,
      "booking_source": "app",
      "fares": baseFare,
      "total_charges": totalFare,
      "arriving_from" :swapController.arrivalTimeController.text,
      "flight_number": swapController.flightNumberController.text,
      "subsidiary_id": 51/*61*/,
      "child_seat": childSeat.isNotEmpty
          ? childSeat
          : (childrenCount.value > 0
          ? jsonEncode([
        {
          "child": childrenCount.value.toString(),
          "age": ageController.text.trim(),
        }
      ])
          : []),

      // Customer ko stringify kar dein agar indexing masla kar rahi hai
      "customer": jsonEncode([
        {
          "name": "${profileController.profileData!.customer!.name}",
          "email": profileController.profileData!.customer!.email,
          "mobile": profileController.profileData!.customer!.mobile,
          "telephone": profileController.profileData!.customer!.mobile,
          "blacklist": false,
        },
      ]),

      // VIAPOINTS ko jsonEncode karein - Yeh nulls ko preserve karega
      "viapoints": jsonEncode(finalViaPoints),
    };

    FormData formData = FormData.fromMap(dataMap);

    // API Call
    // Response<dynamic>? respo nse = await ApiService.post(
    var response = await ApiService.post(
        formData,
        "bookings/add",
        multiPart: true,
        auth: true,
        sendCompanyId: true
    );

    if (response!.statusCode == 200) {
      final data = response.data;
      // bookings list
      final List bookings = data['bookings'];

      bookingId = bookings[0]['id'].toString();

      getBookingById();

      print("BOOKING ID ✅ => $bookingId");

      print("SUCCESS ✅ => ${response.data}");



      //Get.off(RideSearchScreen());
      //Get.toNamed("/RideSearchScreen  ");
      BotToast.showText(text: "Booking Created");
    } else {
      print("FAILED ❌ => ${response.data}");
      BotToast.showText(text: "Booking Failed");
    }
  }

  ///================================================   fare calculation api
  double baseFare = 0;
  double totalFare = 0;

  Future<void> calculateFareApi() async {
    Map<String, dynamic> dataMap = {
      "miles": swapController.totalRouteDistanceMiles,
      "pickup_date": getDate,
      "pickup_time": getTime,
      "vehicle_type_id": selectedVehicleId,

      "pickup": swapController.pickUp.text,
      "dropoff": swapController.dropOff.text,

      "journey_type_id": 1,

      "pickup_latitude": swapController.selectedPickUPLat,
      "pickup_longitude": swapController.selectedPickUPLon,
    };

    FormData formData = FormData.fromMap(dataMap);

    Response<dynamic>? response = await ApiService.post(
        formData,
        "fares/calculate-fare",
        multiPart: true,
        auth: true,
        sendCompanyId: true
    );

    if (response!.statusCode == 200) {
      final res = response.data;

      final data = res['data']; // 🔥 IMPORTANT FIX

      baseFare = (data['fare'] ?? 0).toDouble();
      totalFare = (data['total_fare'] ?? 0).toDouble();

      print("FARE CALCULATED ✅ => $data");
      print("BASE FARE => $baseFare");
      print("TOTAL FARE => $totalFare");

      BotToast.showText(text: "Fare Calculated Successfully");
    }
  }

  ///================================================   booking cancel api

  Future<void> rideCancelApi() async {
    print(bookingId);
    FormData formData = FormData.fromMap({"booking_status_id": 12});

    var response = await ApiService.post(
      formData,
      "bookings/status/$bookingId",

      multiPart: false,
      auth: false,
    );

    if (response!.statusCode == 200) {
      BotToast.showText(text: "Booking Cancel Success");
      print(bookingId);
      isFromHistory = false;
      Get.offAllNamed(RouteNames.dashboard);
      return;
    }
  }

  ///================================================   Driver detail  Api

  Timer? _timer;
  String? currentDriverId;

  //
  BookingGetById? bookingData;
  Booking? currentBooking;
  String? getBookingId;

  void setBookingData(Map data) {
    try {
      bookingData = BookingGetById.fromJson(Map<String, dynamic>.from(data));

      final booking = bookingData?.booking;

      if (booking != null) {
        swapController.setBookingRoute(booking);

        // 2. Ride Complete ke liye save
        currentBooking = booking;
        GetStorage().write("booking", booking.toJson());
      }

      getBookingId = booking?.id;
      debugPrint("Booking Stored ✅ ID: $getBookingId");
      debugPrint(
        "=======================================Current Booking Stored ✅ ID: ${currentBooking?.totalCharges}",
      );
      update();
    } catch (e) {
      debugPrint("Booking Parse Error: $e");
    }
  }

  var isLoading = true.obs;
  var bookingStatus = "".obs;
  var driverName = "".obs;
  var vehicleColor = "".obs;
  var vehicleNumber = "".obs;

  DriverGetbyId? driverGetbyId;

  // 🔥 START POLLING
  void startPolling(String driverId) {
    currentDriverId = driverId;

    stopPolling();

    // 🚀 Pehli bar foran hit karo taake driver location aur route bina delay ke load ho
    _hitDriverApi(driverId);
    //
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _hitDriverApi(driverId);
    });

    // 🔌 Live updates via socket (replaces the polling above)
    // startSocket(driverId);
  }

  // 🔥 STOP POLLING
  void stopPolling() {
    _timer?.cancel();
    _timer = null;
    stopSocket();
  }

  bool hasNavigated = false;
  // ===========================================================================
  // DRIVER LIVE UPDATE  (shared by polling AND socket)
  // ===========================================================================
  //
  //   Polling : startPolling() -> _hitDriverApi() ----\
  //                                                    +--> _applyDriverUpdate()
  //   Socket  : onDriverSocketUpdate(data) -----------/
  //
  // When socket is ready: comment out `_hitDriverApi` + the Timer in
  // `startPolling`, and call `onDriverSocketUpdate(payload)` from the socket
  // listener. Nothing else needs to change.

  // 🔥 API CALL (polling - every 1 second)
  Future<void> _hitDriverApi(String driverId) async {
    // Dashboard par ja chuke hain to polling ignore karo
    if (hasNavigatedToDashboard) {
      stopPolling();
      return;
    }

    try {
      var response = await ApiService.get(
        "drivers/getbyid/$driverId",
        auth: true,
      );

      if (response != null && response.statusCode == 200) {
        _applyDriverUpdate(DriverGetbyId.fromJson(response.data));
      }
    } catch (e, s) {
      debugPrint("Polling API error: $e");
      debugPrint("Stack trace: $s");
    }
  }

  // 🔌 SOCKET HANDLER
  /// Call this from the socket listener, e.g.
  ///   socket.on('driver_location', (data) => rideController.onDriverSocketUpdate(data));
  ///
  /// [data] can be a JSON String or a Map. It must have the same shape as the
  /// `drivers/getbyid/<id>` API response (`{ "driver": { ..., latitude,
  /// longitude, booking_status, vehicle: {...} } }`).
  void onDriverSocketUpdate(dynamic data) {
    // Dashboard par ja chuke hain to socket update ignore karo
    if (hasNavigatedToDashboard) return;

    try {
      final decoded = data is String ? jsonDecode(data) : data;
      if (decoded is! Map) {
        debugPrint("Socket driver update ignored (not a Map): $data");
        return;
      }

      _applyDriverUpdate(
        DriverGetbyId.fromJson(Map<String, dynamic>.from(decoded)),
      );
    } catch (e, s) {
      debugPrint("Socket driver update error: $e");
      debugPrint("Stack trace: $s");
    }
  }

  // ===========================================================================
  // 🔌 SOCKET (demo)
  // ===========================================================================
  io.Socket? _socket;

  /// Connects to the socket server and forwards driver updates to
  /// [onDriverSocketUpdate]. Does nothing until SocketConstants.url is set.
  void startSocket(String driverId) {
    if (!SocketConstants.isConfigured) {
      debugPrint("Socket not configured (SocketConstants.url) - skipped");
      return;
    }

    stopSocket();

    try {
      final socket = io.io(
        SocketConstants.url,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'token': TokenManager.token})
            .enableReconnection()
            .disableAutoConnect()
            .build(),
      );

      socket.onConnect((_) {
        debugPrint("Socket connected: ${socket.id}");
        socket.emit(SocketConstants.joinEvent, {'driver_id': driverId});
      });
      socket.on(SocketConstants.driverUpdateEvent, onDriverSocketUpdate);
      socket.onDisconnect((reason) => debugPrint("Socket disconnected: $reason"));
      socket.onConnectError((e) => debugPrint("Socket connect error: $e"));
      socket.onError((e) => debugPrint("Socket error: $e"));

      _socket = socket;
      socket.connect();
    } catch (e) {
      debugPrint("Socket start error: $e");
    }
  }

  void stopSocket() {
    final socket = _socket;
    if (socket == null) return;
    _socket = null;
    try {
      socket.off(SocketConstants.driverUpdateEvent);
      socket.dispose();
    } catch (e) {
      debugPrint("Socket stop error: $e");
    }
  }

  // 🚗 CORE: driver data -> observables, car position, polylines, navigation
  void _applyDriverUpdate(DriverGetbyId model) {
    driverGetbyId = model;

    final driver = model.driver;
    final vehicle = driver.vehicle;

    driverName.value = driver.name ?? "";
    bookingStatus.value = driver.bookingStatus ?? "";
    vehicleColor.value = vehicle.color ?? "";
    vehicleNumber.value = vehicle.vehicleNumber ?? "";

    double lat = double.tryParse(driver.latitude.toString()) ?? 0.0;
    double lng = double.tryParse(driver.longitude.toString()) ?? 0.0;

    swapController.animateDriverTo(lat, lng);
    ///        =====================================================  driver to pickup
    if (!swapController.hasFetchedDriverRoute && !swapController.hasReachedPickup.value) {
      swapController.fetchDriverRoute();
    }

    String statusStr = bookingStatus.value.trim().toLowerCase();
    if (statusStr == "arrived" ||
        statusStr == "picked up" ||
        statusStr == "pickedup" ||
        statusStr == "started" ||
        statusStr == "ongoing" ||
        statusStr == "ontrip" ||
        statusStr == "on trip"
    ) {
      if (!swapController.hasReachedPickup.value) {
        swapController.hasReachedPickup.value = true;
        swapController.driverToPickupPolyline.clear();
        swapController.driverRoutePoints.clear();
        swapController.update(["map"]);
      }
    }

    isLoading.value = false;

    debugPrint("Driver Lat: $lat");
    debugPrint("Driver Lng: $lng");
    debugPrint("Booking Status: ${bookingStatus.value}");

    // Agar Dashboard par nahi gaye aur pehle navigate nahi hua
    if (!hasNavigatedToDashboard &&
        !hasNavigated &&
        bookingStatus.value.trim() == "Available") {
      hasNavigated = true;
      stopPolling();

      Get.offAllNamed(RouteNames.rideComplete);
    }
  }
  //   Future<void> _hitDriverApi(String driverId) async {
  //     try {
  //       var response = await ApiService.get(
  //         "drivers/getbyid/$driverId",
  //         auth: true,
  //       );
  //
  //       if (response != null && response.statusCode == 200) {
  //         driverGetbyId = DriverGetbyId.fromJson(response.data);
  //
  //         final driver = driverGetbyId!.driver;
  //         final vehicle = driver.vehicle;
  //
  //         // ✅ SAFE UPDATE (NO NULL CRASH)
  //         driverName.value = driver.name ?? "";
  //         bookingStatus.value = driver.bookingStatus ?? "";
  //         vehicleColor.value = vehicle.color ?? "";
  //         vehicleNumber.value = vehicle.vehicleNumber ?? "";
  //
  //         // ==============================
  //         // 🔥 LOCATION FIX (STRING → DOUBLE)
  //         // ==============================
  //         double lat = double.tryParse(driver.latitude.toString()) ?? 0.0;
  //         double lng = double.tryParse(driver.longitude.toString()) ?? 0.0;
  //
  //         swapController.driverLat.value = lat;
  //         swapController.driverLng.value = lng;
  //         // swapController.update();
  //        // swapController.update(["map"]); // 🔥 important
  //
  //         isLoading.value = false;
  //
  //         debugPrint("Driver Lat: $lat");
  //         debugPrint("Driver Lng: $lng");
  //
  //
  //         debugPrint("Booking Status: ${bookingStatus.value}");
  //         print("image ==================================== >>>> ${driver.image}");
  //
  //         // ==============================
  //         // RIDE COMPLETE CONDITION
  //         // ==============================
  //         if (bookingStatus.value.trim() == "Available" && !hasNavigated) {
  //           hasNavigated = true;
  //           stopPolling();
  //           Get.offAllNamed(RouteNames.rideComplete);
  //         }
  //         // if (bookingStatus.value.trim() == "Available") {
  //         //
  //         //   stopPolling();
  //         //
  //         //   Get.offAllNamed(RouteNames.rideComplete);
  //         // }
  //       }
  //     } catch (e, s) {
  //       debugPrint("Polling API error: $e");
  //       debugPrint("Stack trace: $s");
  //     }
  //   }

  ///  ===========================================  booking status check
  ///
  ///
  bool hasNavigatedToDashboard = false;
  Future<int?> checkBookingStatus(String bookingId) async {
    var response = await ApiService.get(
      "bookings/check-status-customer/$bookingId",
      auth: true,
    );

    if (response != null && response.statusCode == 200) {
      bool bookingStatus = response.data["booking_status"] ?? false;
      int bookingStatusId = response.data["booking_status_id"] ?? 0;

      if (bookingStatus == true &&
          bookingStatusId == 11 &&
          !hasNavigatedToDashboard) {
        hasNavigatedToDashboard = true;

        stopPolling(); // polling band
        hasNavigated = true; // RideComplete navigation bhi band

        Get.offAllNamed(RouteNames.dashboard);

        return bookingStatusId;
      }

      return bookingStatusId;
    }

    return null;
  }
  // Future<int?> checkBookingStatus(String bookingId) async {
  //   var response = await ApiService.get(
  //     "bookings/check-status-customer/$bookingId",
  //     auth: true,
  //   );
  //
  //   if (response != null && response.statusCode == 200) {
  //     bool bookingStatus = response.data["booking_status"] ?? false;
  //     int bookingStatusId = response.data["booking_status_id"] ?? 0;
  //
  //     if (bookingStatus == true && bookingStatusId == 11) {
  //       Get.offAllNamed(RouteNames.dashboard);
  //     }
  //
  //     return bookingStatusId;
  //   }
  //
  //   return null;
  // }




  ///===========================================================  pdf booking working
  bool isBookingLoading = false;
  Future<void> getBookingById() async {
    try {
      isBookingLoading = true;
      update();

      debugPrint("Calling Booking API: $bookingId");

      Response? response = await ApiService.get(
        "bookings/get-driver-customer-by-id/$bookingId",
        auth: true,
      );

      if (response != null && response.statusCode == 200) {
        bookingData = BookingGetById.fromJson(response.data);
        // Get.offAllNamed(RouteNames.bookingConfirmation);
        debugPrint("Booking Data => ${bookingData?.booking?.referenceNumber}");


      } else {
        debugPrint("Booking API Failed: ${response?.statusCode}");
      }
    } catch (e) {
      debugPrint("Booking API Error: $e");
    } finally {
      isBookingLoading = false;
      update();
    }
  }
  /// ////////////////////////////////
  // Future<void> generatePdf() async {
  //   try {
  //     if (bookingData == null || bookingData!.booking == null) {
  //       Get.snackbar(
  //         "Error",
  //         "Booking data not found.",
  //         snackPosition: SnackPosition.BOTTOM,
  //       );
  //       return;
  //     }
  //
  //     final booking = bookingData!.booking!;
  //
  //     final pdf = pw.Document();
  //
  //     pdf.addPage(
  //       pw.Page(
  //         build: (context) {
  //           return pw.Padding(
  //             padding: const pw.EdgeInsets.all(20),
  //             child: pw.Column(
  //               crossAxisAlignment: pw.CrossAxisAlignment.start,
  //               children: [
  //                 pw.Text(
  //                   "Booking Confirmation",
  //                   style: pw.TextStyle(
  //                     fontSize: 24,
  //                     fontWeight: pw.FontWeight.bold,
  //                   ),
  //                 ),
  //
  //                 pw.SizedBox(height: 20),
  //
  //                 _pdfRow("Reference Number", booking.referenceNumber),
  //                 _pdfRow("Passenger Name", booking.name),
  //                 _pdfRow("Mobile Number", booking.mobile),
  //                 _pdfRow("Email", booking.email),
  //
  //                 _pdfRow("Pickup", booking.pickup),
  //                 _pdfRow("Dropoff", booking.dropoff),
  //
  //                 _pdfRow("Date", booking.pickupDate),
  //                 _pdfRow("Time", booking.pickupTime),
  //
  //                 _pdfRow(
  //                   "Journey Type",
  //                   booking.journeyType?.journeyType,
  //                 ),
  //
  //                 _pdfRow(
  //                   "Vehicle Type",
  //                   booking.vehicleType?.name,
  //                 ),
  //
  //                 _pdfRow(
  //                   "Payment Method",
  //                   booking.paymentType?.name,
  //                 ),
  //
  //                 _pdfRow("Passengers", booking.passengers),
  //                 _pdfRow("Luggages", booking.luggages),
  //                 _pdfRow("Hand Luggages", booking.handLuggages),
  //                 _pdfRow("Fare", booking.totalCharges),
  //
  //                 pw.SizedBox(height: 25),
  //
  //                 pw.Divider(),
  //
  //                 pw.Text(
  //                   "Thank you for booking with Nexus Tech Groups Ltd.",
  //                   style: const pw.TextStyle(fontSize: 14),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       ),
  //     );
  //
  //     // Storage Permission
  //     if (Platform.isAndroid) {
  //       await Permission.manageExternalStorage.request();
  //       await Permission.storage.request();
  //     }
  //
  //     Directory directory;
  //
  //     if (Platform.isAndroid) {
  //       directory = Directory("/storage/emulated/0/Download");
  //
  //       if (!await directory.exists()) {
  //         directory = await getExternalStorageDirectory() ??
  //             await getApplicationDocumentsDirectory();
  //       }
  //     } else {
  //       directory = await getApplicationDocumentsDirectory();
  //     }
  //
  //     final file = File(
  //       "${directory.path}/Booking_${booking.referenceNumber}.pdf",
  //     );
  //
  //     await file.writeAsBytes(await pdf.save());
  //
  //     Get.snackbar(
  //       "Success",
  //       "PDF Downloaded Successfully\n${file.path}",
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.green,
  //       colorText: Colors.white,
  //       duration: const Duration(seconds: 4),
  //     );
  //
  //     // Automatically Open PDF
  //     await OpenFilex.open(file.path);
  //   } catch (e) {
  //     Get.snackbar(
  //       "PDF Error",
  //       e.toString(),
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }
  /// Generate PDF & Share
  Future<void> generatePdf() async {
    try {
      if (bookingData == null || bookingData!.booking == null) {
        Get.snackbar(
          "Error",
          "Booking data not found.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final booking = bookingData!.booking!;
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (context) {
            return pw.Padding(
              padding: const pw.EdgeInsets.all(20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Booking Confirmation",
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 20),

                  _pdfRow("Reference Number", booking.referenceNumber),
                  _pdfRow("Passenger Name", booking.name),
                  _pdfRow("Mobile Number", booking.mobile),
                  _pdfRow("Email", booking.email),
                  _pdfRow("Pickup", booking.pickup),
                  _pdfRow("Dropoff", booking.dropoff),
                  _pdfRow("Date", booking.pickupDate),
                  _pdfRow("Time", booking.pickupTime),
                  _pdfRow("Journey Type", booking.journeyType?.journeyType),
                  _pdfRow("Vehicle Type", booking.vehicleType?.name),
                  _pdfRow("Payment Method", booking.paymentType?.name),
                  _pdfRow("Passengers", booking.passengers),
                  _pdfRow("Luggages", booking.luggages),
                  _pdfRow("Hand Luggages", booking.handLuggages),
                  _pdfRow("Fare", booking.totalCharges),

                  pw.SizedBox(height: 20),
                  pw.Divider(),

                  pw.Text(
                    "Thank you for booking with Nexus Tech Groups Ltd.",
                  ),
                ],
              ),
            );
          },
        ),
      );

      // Temporary file
      final tempDir = await getTemporaryDirectory();

      final tempFile = File(
        "${tempDir.path}/Booking_${booking.referenceNumber}.pdf",
      );

      await tempFile.writeAsBytes(await pdf.save());

      // Save dialog
      final savedPath = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          sourceFilePath: tempFile.path,
          fileName: "Booking_${booking.referenceNumber}.pdf",
        ),
      );

      if (savedPath != null) {
        Get.snackbar(
          "Success",
          "PDF downloaded successfully.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Cancelled",
          "PDF download cancelled.",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "PDF Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }




  /// PDF Row Widget
  pw.Widget _pdfRow(String title, dynamic value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 130,
            child: pw.Text(
              "$title :",
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value?.toString() ?? "",
            ),
          ),
        ],
      ),
    );
  }
}

///