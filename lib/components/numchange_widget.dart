import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NumChangeWidget extends StatefulWidget {
  final double height;
  final int num;
  final ValueChanged<int> onValueChanged;
  const NumChangeWidget({Key? key, this.height = 30.0, this.num = 0, required this.onValueChanged}) : super(key: key);
  @override
  State<NumChangeWidget> createState() => _NumChangeWidgetState();

}

class _NumChangeWidgetState extends State<NumChangeWidget> {

  TextEditingController numTF = TextEditingController();

  int countNum = 0;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    countNum = widget.num;

    numTF.text = '$countNum';

  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(2.0)),
        border: Border.all(color: Colors.grey, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            onTap: _minusNum,
            child: Container(
              color: Colors.white,
              width: 25.0,
              alignment: Alignment.center,
              child: Image.asset('images/ic_minus.png',width: 15,height: 15,), // 设计图
            ),
          ),
          Container(
            width: 0.5,
            color: Colors.grey,
          ),
          Container(
            width: 35.0,
            alignment: Alignment.center,
            color: Colors.white,
            child: TextField(
              controller: numTF,
              onSubmitted: (value){
                widget.onValueChanged(int.parse(value));
                countNum = int.parse(value);
                setState(() {

                });
              },
              onTapOutside: (ev){
                countNum = int.parse(numTF.text);
                widget.onValueChanged(int.parse(numTF.text));
                setState(() {

                });
              },
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.number,
              textAlignVertical: TextAlignVertical.center,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              decoration: const InputDecoration(
                border: InputBorder.none,
                isCollapsed: true
              ),
              style: TextStyle(fontSize: 13),textAlign: TextAlign.center,
            )
            // Text(widget.num.toString(), maxLines: 1,
            //   style: TextStyle(fontSize: 20.0, color: Colors.black),),
          ),
          Container(
            width: 0.5,
            color: Colors.grey,
          ),
          GestureDetector(
            onTap: _addNum,
            child: Container(
              width: 25.0,
              color: Colors.white,
              alignment: Alignment.center,
              child: Image.asset('images/ic_shop_add.png',width: 15,height: 15,), // 设计图
            ),
          ),
        ],
      ),
    );
  }

  void _minusNum() {
    if (countNum == 0) {
      return;
    }

    setState(() {
      countNum -= 1;

      widget.onValueChanged(countNum);
          numTF.text = '${countNum}';

    });
  }

  void _addNum() {
    setState(() {
      countNum += 1;

      widget.onValueChanged(countNum);
      numTF.text = '${countNum}';
    });
  }
}