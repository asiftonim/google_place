import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_place/google_place.dart';

class SearchLocationController extends GetxController {
  final String googleApiKey = "AIzaSyBVzk0Cka8DEOHbS3zUSZTx29nwxKHn_nk";
  late GooglePlace googlePlace;

  var predictions = <AutocompletePrediction>[].obs;
  var searchController = TextEditingController();
  var selectedLatLng = Rxn<LatLng>();
  var selectedMarker = Rxn<Marker>();
  GoogleMapController? mapController;

  @override
  void onInit() {
    super.onInit();
    googlePlace = GooglePlace(googleApiKey);
  }

  /// =========================== Search locations =============================
  Future<void> searchLocation(String value) async {
    if (value.isEmpty) {
      predictions.clear();
      return;
    }
    var result = await googlePlace.autocomplete.get(value);
    if (result != null && result.predictions != null) {
      predictions.value = result.predictions!;
    }
  }

  /// ================================== Select and show place on map ==================================
  ///
  Future<void> selectPlace(String placeId, String description) async {
    var details = await googlePlace.details.get(placeId);
    if (details != null && details.result != null) {
      var location = details.result!.geometry!.location!;
      LatLng latLng = LatLng(location.lat!, location.lng!);

      selectedLatLng.value = latLng;
      selectedMarker.value = Marker(
        markerId: const MarkerId('selected'),
        position: latLng,
        infoWindow: InfoWindow(title: description),
      );
      predictions.clear();
      searchController.text = description;

      // Move map camera
      mapController?.animateCamera(CameraUpdate.newLatLng(latLng));
    }
  }
}
