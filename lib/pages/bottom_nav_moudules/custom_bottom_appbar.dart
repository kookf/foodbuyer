import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';

class CustomBottom extends StatefulWidget {
  const CustomBottom({Key? key}) : super(key: key);

  @override
  State<CustomBottom> createState() => _CustomBottomState();
}

class _CustomBottomState extends State<CustomBottom> {
  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: 55,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: kDTCloud500,
              borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            height: 30,
            width: 30,
            child: Center(
              child: Image.asset('images/ic_bottom_home.png',
                width: 15,height: 15,color: Colors.white,),
            ),
          ),
          Container(
            margin: EdgeInsets.all(0),
            decoration: BoxDecoration(
                color: kDTCloud500,
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            height: 30,
            width: 30,
            child: Center(
              child: Image.asset('images/ic_bottom_home.png',
                width: 15,height: 15,color: Colors.white,),
            ),
          ),
          Container(
            margin: EdgeInsets.all(0),
            decoration: BoxDecoration(
                color: kDTCloud500,
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            height: 30,
            width: 30,
            child: Center(
              child: Image.asset('images/ic_bottom_home.png',
                width: 15,height: 15,color: Colors.white,),
            ),
          ),
          Container(
            margin: EdgeInsets.all(0),
            decoration: BoxDecoration(
                color: kDTCloud500,
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            height: 30,
            width: 30,
            child: Center(
              child: Image.asset('images/ic_bottom_home.png',
                width: 15,height: 15,color: Colors.white,),
            ),
          ),
          Container(
            margin: EdgeInsets.all(0),
            decoration: BoxDecoration(
                color: kDTCloud500,
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            height: 30,
            width: 30,
            child: Center(
              child: Image.asset('images/ic_bottom_home.png',
                width: 15,height: 15,color: Colors.white,),
            ),
          ),
        ],
      ),
    );
  }
}
