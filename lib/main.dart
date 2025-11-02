import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_place/google_place.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:  SearchLocationScreen(),
    );
  }
}

class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({Key? key}) : super(key: key);

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final String googleApiKey = "AIzaSyBVzk0Cka8DEOHbS3zUSZTx29nwxKHn_nk";
  late GooglePlace googlePlace;
  List<AutocompletePrediction> predictions = [];
  final TextEditingController searchController = TextEditingController();
  GoogleMapController? mapController;
  LatLng? selectedLatLng;
  Marker? selectedMarker;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace(googleApiKey);
  }

  void searchLocation(String value) async {
    if (value.isEmpty) return;
    var result = await googlePlace.autocomplete.get(value);
    if (result != null && result.predictions != null) {
      setState(() {
        predictions = result.predictions!;
      });
    }
  }

  Future<void> selectPlace(String placeId, String description) async {
    var details = await googlePlace.details.get(placeId);
    if (details != null && details.result != null) {
      var location = details.result!.geometry!.location!;
      LatLng latLng = LatLng(location.lat!, location.lng!);

      setState(() {
        selectedLatLng = latLng;
        selectedMarker = Marker(
          markerId: const MarkerId('selected'),
          position: latLng,
          infoWindow: InfoWindow(title: description),
        );
        predictions.clear();
        searchController.text = description;
      });

      // Move map camera
      mapController?.animateCamera(CameraUpdate.newLatLng(latLng));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Search Location")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  decoration: const InputDecoration(
                    hintText: "Search location",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: searchLocation,
                ),
                if (predictions.isNotEmpty)
                  Container(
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
                      itemCount: predictions.length,
                      itemBuilder: (context, index) {
                        final prediction = predictions[index];
                        return ListTile(
                          title: Text(prediction.description ?? ""),
                          onTap: () => selectPlace(
                            prediction.placeId!,
                            prediction.description ?? "",
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
           Container(
              height: 100,
              width: 300,
              child: GoogleMap(
                onMapCreated: (controller) => mapController = controller,
                initialCameraPosition: const CameraPosition(
                  target: LatLng(23.8103, 90.4125), // Dhaka default
                  zoom: 12,
                ),
                markers: selectedMarker != null
                    ? {selectedMarker!}
                    : <Marker>{},
              ),
            ),

        ],
      ),
    );
  }
}

