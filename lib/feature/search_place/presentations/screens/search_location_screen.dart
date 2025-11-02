import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../controllers/search_location_controller.dart';


class SearchLocationScreen extends StatelessWidget {
  const SearchLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SearchLocationController());

    return Scaffold(
      appBar: AppBar(title: const Text("Search Location")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: controller.searchController,
                  decoration: const InputDecoration(
                    hintText: "Search location",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: controller.searchLocation,
                ),

                ///========================== Suggestion List ============================
                Obx(() {
                  if (controller.predictions.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      itemCount: controller.predictions.length,
                      itemBuilder: (context, index) {
                        final prediction = controller.predictions[index];
                        return ListTile(
                          title: Text(prediction.description ?? ""),
                          onTap: () => controller.selectPlace(
                            prediction.placeId!,
                            prediction.description ?? "",
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          ///=================================== Google Map container =============================
          Obx(() {
            return Container(
              height: 250,
              width: double.infinity,
              margin: const EdgeInsets.all(8),
              child: GoogleMap(
                onMapCreated: (mapController) =>
                controller.mapController = mapController,
                initialCameraPosition: const CameraPosition(
                  target: LatLng(23.8103, 90.4125), // Dhaka
                  zoom: 12,
                ),
                markers: controller.selectedMarker.value != null
                    ? {controller.selectedMarker.value!}
                    : <Marker>{},
              ),
            );
          }),
        ],
      ),
    );
  }
}
