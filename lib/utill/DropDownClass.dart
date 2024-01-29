import 'package:flutter/material.dart';


// ignore: must_be_immutable
class DropDownClass extends StatelessWidget {
  var _hint;
  List? _list = [];
  Color? _dropDownColor;
  List get list => _list!;
  dynamic Function(dynamic)? _listener;
  dynamic Function(dynamic)? _objectListener;

  DropDownClass({
    List? list,
    var hint,
    Color? dropDownColor,
    bool border = true,
    dynamic Function(dynamic)? listener,
    dynamic Function(dynamic)? objectListener,
  })  : _list = list,
        _hint = hint,
        _dropDownColor = dropDownColor,
        _listener = listener,
        _objectListener = objectListener;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          // value: _val,
          //  value: _hint??"",
          dropdownColor: _dropDownColor ?? Colors.black87,
          decoration: InputDecoration(
              border: InputBorder.none, fillColor: Colors.white, filled: true),
          style: TextStyle(
            color: Color(0xff272727),
            fontWeight: FontWeight.w300,
          ),
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: Colors.black87,
          ),
          hint: Text(_hint,
              style: TextStyle(
                color: Color(0xff272727),
                fontWeight: FontWeight.w300,
              )),
          items: list.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: new Text(item,
                  style: TextStyle(
                    color: Color(0xff272727),
                    fontWeight: FontWeight.w300,
                  )),
            );
          }).toList(),
          onChanged: (value) {
            if (_listener != null) _listener!.call(value);
            // if(_listType == "focus"){
            //   list.map((item) {
            //     if (item.minutes.toString() == value) {
            //       if (_objectListener != null) _objectListener!.call(item);
            //     }
            //   }).toList();
            // }
          },
        ),
      ),
    );
  }
}
