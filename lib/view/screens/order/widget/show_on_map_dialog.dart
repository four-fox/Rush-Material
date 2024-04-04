import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';

class ShowOnMapDialog extends StatelessWidget {
  final num lat;
  final num lng;
   ShowOnMapDialog({Key? key,required this.lat,required this.lng}) : super(key: key);


  @override



  Widget build(BuildContext context) {



    return  Dialog(
      child: SizedBox(
        height: 250,
        width: MediaQuery.of(context).size.width,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
          child:  GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: LatLng(lat.toDouble(), lng.toDouble()),
              zoom: 15,
            ),
            markers: {
              Marker(
                markerId: MarkerId("location"),
                position: LatLng(lat.toDouble(), lng.toDouble()),
              ),
            },
            zoomControlsEnabled: false,
            compassEnabled: false,
            indoorViewEnabled: true,
            mapToolbarEnabled: false,
          ),
        ),
      ),
    );
  }
}
