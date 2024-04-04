import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/order_provider.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_app_bar.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/custom_loader.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/tracking/painter/line_dashed_painter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class TrackingResultScreen extends StatelessWidget {
  final String orderID;
  const TrackingResultScreen({Key? key, required this.orderID}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Provider.of<OrderProvider>(context, listen: false).initTrackingInfo(orderID);
    List<String> statusList = ['pending', 'confirmed', 'processing', 'out_for_delivery', 'delivered'];


    return Scaffold(
      backgroundColor: ColorResources.getIconBg(context),
      body: Column(
        children: [
          CustomAppBar(title: getTranslated('DELIVERY_STATUS', context)),

          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, tracking, child) {
                String? status = tracking.trackingModel != null ? tracking.trackingModel!.orderStatus : '';
                return tracking.trackingModel != null ? statusList.contains(status) ?
                ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Container(
                      margin: const EdgeInsets.all(Dimensions.marginSizeDefault),
                      decoration: BoxDecoration(color: Theme.of(context).highlightColor, borderRadius: BorderRadius.circular(5)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,
                              vertical: Dimensions.paddingSizeExtraSmall),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(getTranslated('PARCEL_STATUS', context)!, style: titilliumSemiBold),
                                RichText(text: TextSpan(text: getTranslated('ORDER_ID', context),
                                  style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                  children: <TextSpan>[
                                    TextSpan(text: orderID, style: titilliumSemiBold),],
                                ),)
                              ],
                            ),
                          ),
                          Container(width: double.infinity, height: 1,
                            margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            color: ColorResources.getPrimary(context),),
                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          // ListView.builder(
                          //   itemCount: 4, // Adjust the number of items as needed
                          //   itemBuilder: (context, index) {
                          //     String? title;
                          //     Color? color;
                          //
                          //     // Determine title and color based on index and status
                          //     switch (index) {
                          //       case 0:
                          //         title = status == 'pending'
                          //             ? getTranslated('processing', context)
                          //             : getTranslated('ORDER_PLACED_PREPARING', context);
                          //         color = ColorResources.getHarlequin(context);
                          //         break;
                          //       case 1:
                          //         title = status == 'pending'
                          //             ? getTranslated('pending', context)
                          //             : status == 'confirmed'
                          //             ? getTranslated('processing', context)
                          //             : getTranslated('ORDER_PICKED_SENDING', context);
                          //         color = ColorResources.getCheris(context);
                          //         break;
                          //       case 2:
                          //         title = status == 'pending'
                          //             ? getTranslated('pending', context)
                          //             : status == 'confirmed'
                          //             ? getTranslated('pending', context)
                          //             : status == 'processing'
                          //             ? getTranslated('processing', context)
                          //             : getTranslated('RECEIVED_LOCAL_WAREHOUSE', context);
                          //         color = ColorResources.getColombiaBlue(context);
                          //         break;
                          //       case 3:
                          //         title = status == 'pending'
                          //             ? getTranslated('pending', context)
                          //             : status == 'confirmed'
                          //             ? getTranslated('pending', context)
                          //             : status == 'processing'
                          //             ? getTranslated('pending', context)
                          //             : status == 'out_for_delivery'
                          //             ? getTranslated('processing', context)
                          //             : getTranslated('DELIVERED', context);
                          //         color = Theme.of(context).primaryColor;
                          //         break;
                          //       default:
                          //         title = '';
                          //         color = Colors.transparent;
                          //     }
                          //
                          //     return CustomStepper(
                          //       title: title,
                          //       color: color,
                          //       isLastItem: index == 3,
                          //     );
                          //   },
                          // )


                          ///-----Stepper

                          // ListView.builder(
                          //   shrinkWrap: true,
                          //
                          //   itemCount: tracking.trackingModel!.orderStatusHistory!.length, // Adjust the number of items as needed
                          //   itemBuilder: (context, index) {
                          //     return
                          //
                          //
                          //
                          //
                          //       CustomStepper(
                          //       title:
                          //       tracking.trackingModel!.orderStatusHistory![index].status == 'delivered'
                          //           ? getTranslated('DELIVERED', context)
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'confirmed'
                          //           ?
                          //
                          //       getTranslated('ORDER_PICKED_SENDING', context)
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'processing'
                          //           ? getTranslated('RECEIVED_LOCAL_WAREHOUSE', context)
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'out_for_delivery'
                          //           ? "Out for Delivery"
                          //           : getTranslated('pending', context),
                          //       color:   tracking.trackingModel!.orderStatusHistory![index].status == 'delivered'
                          //           ?     Theme.of(context).primaryColor
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'confirmed'
                          //           ?  ColorResources.getColombiaBlue(context)
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'processing'
                          //           ?  ColorResources.getCheris(context)
                          //           : tracking.trackingModel!.orderStatusHistory![index].status == 'out_for_delivery'
                          //           ?  ColorResources.getHarlequin(context)
                          //           :  Theme.of(context).primaryColor,
                          //
                          //       timeModify:DateFormat('EEEE dd, MM, yyyy').format(DateTime.parse(tracking.trackingModel!.orderStatusHistory![index].createdAt!).toLocal()),
                          //
                          //       isLastItem:index == tracking.trackingModel!.orderStatusHistory!.length - 1 ? true : false ,
                          //     );
                          //   },
                          // )

///===========================

                          // Steppers
                          CustomStepper(title: status == 'pending' ?
                          getTranslated('processing', context) : getTranslated('ORDER_PLACED_PREPARING', context),
                              color: ColorResources.getHarlequin(context),
                            timeModify:  tracking.trackingModel!.orderStatusHistory!.isNotEmpty ? DateFormat('EEEE dd, MM, yyyy').format(DateTime.parse(tracking.trackingModel!.orderStatusHistory![0].createdAt!).toLocal()):"",
                          ),


                          CustomStepper(title: status == 'pending' ?
                          getTranslated('pending', context) :
                          status == 'confirmed' ? getTranslated('processing', context) :
                          getTranslated('ORDER_PICKED_SENDING', context), color: ColorResources.getCheris(context),
                          timeModify:  tracking.trackingModel!.orderStatusHistory!.length == 2 ? DateFormat('EEEE dd, MM, yyyy').format(DateTime.parse(tracking.trackingModel!.orderStatusHistory![1].createdAt!).toLocal()):"",
                          ),


                          CustomStepper(title: status == 'pending' ?
                          getTranslated('pending', context) :
                          status == 'confirmed' ? getTranslated('pending', context) :
                          status == 'processing' ? getTranslated('processing', context) :
                          getTranslated('RECEIVED_LOCAL_WAREHOUSE', context), color: ColorResources.getColombiaBlue(context),
                            timeModify: tracking.trackingModel!.orderStatusHistory!.length == 3 ? DateFormat('EEEE dd, MM, yyyy').format(DateTime.parse(tracking.trackingModel!.orderStatusHistory![2].createdAt!).toLocal()):"",

                          ),


                          CustomStepper(title:status == 'pending' ?
                          getTranslated('pending', context) : status == 'confirmed' ?
                          getTranslated('pending', context) : status == 'processing' ?
                          getTranslated('pending', context) : status == 'out_for_delivery' ?
                          getTranslated('processing', context) : getTranslated('DELIVERED', context),
                              color: Theme.of(context).primaryColor, isLastItem: true,
                            timeModify: tracking.trackingModel!.orderStatusHistory!.length == 4 ? DateFormat('EEEE dd, MM, yyyy').format(DateTime.parse(tracking.trackingModel!.orderStatusHistory![3].createdAt!).toLocal()):"",
                          ),
                        ],
                      ),
                    ),
                  ],
                ) :

                status == AppConstants.failed ?
                const Center(child: Text('Failed')) : status == AppConstants.returned ?
                const Center(child: Text('Returned')) :
                const Center(child: Text('Cancelled')) : Center(child: CustomLoader(color: Theme.of(context).primaryColor));
              },
            ),
          ),

          // for footer button
          Container(
            height: 45,
            margin: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(color: ColorResources.getImageBg(context), borderRadius: BorderRadius.circular(6)),
            child: TextButton(
              style: TextButton.styleFrom(padding: const EdgeInsets.all(0)),
              onPressed: () =>
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false),
              child: Container(width: double.infinity,
                alignment: Alignment.center,
                child: Text(getTranslated('ORDER_MORE', context)!,
                  style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeLarge,
                      color: ColorResources.getPrimary(context)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomStepper extends StatelessWidget {
  final String? title;
  final String? timeModify;
  final Color color;
  final bool isLastItem;
  const CustomStepper({Key? key, required this.title, required this.color, this.isLastItem = false, this.timeModify}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color myColor;
    if (title == getTranslated('processing', context) || title == getTranslated('pending', context)) {
      myColor = ColorResources.grey;
    } else {
      myColor = color;
    }
    return Container(
      height: isLastItem ? 50 : 100,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                child: CircleAvatar(backgroundColor: myColor, radius: 10.0),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title!, style: titilliumBold),
                  Text(timeModify!, style: titilliumRegular),
                ],
              )
            ],
          ),
          isLastItem
              ? const SizedBox.shrink()
              : Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall, left: Dimensions.paddingSizeLarge),
            child: CustomPaint(painter: LineDashedPainter(myColor)),
          ),
        ],
      ),
    );
  }
}
