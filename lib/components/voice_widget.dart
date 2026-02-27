import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'custom_overlay.dart';

typedef startRecord = Future Function();
typedef stopRecord = Future Function();

class VoiceWidget extends StatefulWidget {
  final Function? startRecord;
  final Function? stopRecord;
  final double? height;
  final EdgeInsets? margin;
  final Decoration? decoration;

  /// startRecord 开始录制回调  stopRecord回调
  const VoiceWidget(
      {Key? key,
      this.startRecord,
      this.stopRecord,
      this.height,
      this.decoration,
      this.margin})
      : super(key: key);

  @override
  _VoiceWidgetState createState() => _VoiceWidgetState();
}

class _VoiceWidgetState extends State<VoiceWidget> {
  // 倒计时总时长
  int _countTotal = 12;

  /// 录音时长
  int seconds = 0;

  double starty = 0.0;
  double offset = 0.0;
  bool isUp = false;
  String textShow = "按住说话";
  String toastShow = "手指上滑,取消发送";
  String voiceIco = "images/voice_volume_1.png";

  ///默认隐藏状态
  bool voiceState = true;
  Timer? _timer;
  int _count = 0;
  OverlayEntry? overlayEntry;

  @override
  void initState() {
    super.initState();
  }

  ///显示录音悬浮布局
  buildOverLayView(BuildContext context) {
    if (overlayEntry == null) {
      overlayEntry = OverlayEntry(builder: (content) {
        return CustomOverlay(
          icon: Column(
            children: <Widget>[
              Container(
                margin: const EdgeInsets.only(top: 10),
                child: _countTotal - _count < 11
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 15.0),
                          child: Text(
                            (_countTotal - _count).toString(),
                            style: TextStyle(
                              fontSize: 70.0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    : Image.asset(
                        voiceIco,
                        width: 100,
                        height: 100,
                      ),
              ),
              Container(
//                      padding: const EdgeInsets.only(right: 20, left: 20, top: 0),
                child: Text(
                  toastShow,
                  style: TextStyle(
                    fontStyle: FontStyle.normal,
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              )
            ],
          ),
        );
      });
      Overlay.of(context)!.insert(overlayEntry!);
    }
  }

  showVoiceView() {
    setState(() {
      textShow = "松开结束";
      voiceState = false;
    });

    ///显示录音悬浮布局
    buildOverLayView(context);
  }

  hideVoiceView() {
    if (_timer!.isActive) {
      if (_count < 1) {
        BotToast.showText(text: '說話時間太短');
        // CommonToast.showView(
        //     context: context,
        //     msg: '说话时间太短',
        //     icon: Text(
        //       '!',
        //       style: TextStyle(fontSize: 80, color: Colors.white),
        //     ));
        isUp = true;
      }
      print('_count == ${_count}');
      seconds = _count;
      _timer?.cancel();
      _count = 0;
    }

    setState(() {
      textShow = "按住说话";
      voiceState = true;
    });

    if (overlayEntry != null) {
      overlayEntry?.remove();
      overlayEntry = null;
    }

    if (isUp) {
      print("取消发送");
    } else {
      print("进行发送");
    }
  }

  moveVoiceView() {
    // print(offset - start);
    setState(() {
      isUp = starty - offset > 100 ? true : false;
      if (isUp) {
        textShow = "松开手指,取消发送";
        toastShow = textShow;
      } else {
        textShow = "松开结束";
        toastShow = "手指上滑,取消发送";
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onLongPressStart: (details) {
            starty = details.globalPosition.dy;
            _timer = Timer.periodic(Duration(milliseconds: 1000), (t) {
              _count++;
              print('_count is 👉 $_count');
              if (_count == _countTotal) {
                hideVoiceView();
              }
            });
            showVoiceView();
          },
          onLongPressEnd: (details) {
            hideVoiceView();
          },
          onLongPressMoveUpdate: (details) {
            offset = details.globalPosition.dy;
            moveVoiceView();
          },
          child: Container(
            height: widget.height ?? 60,
            // color: Colors.blue,
            decoration: widget.decoration ??
                BoxDecoration(
                  borderRadius: new BorderRadius.circular(6.0),
                  border: Border.all(width: 1.0, color: Colors.grey.shade200),
                ),
            margin: widget.margin ?? EdgeInsets.fromLTRB(50, 0, 50, 20),
            child: Center(
              child: Text(
                textShow,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
