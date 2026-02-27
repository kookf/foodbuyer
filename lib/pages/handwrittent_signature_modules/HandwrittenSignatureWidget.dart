import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HandwrittenSignatureWidget extends StatefulWidget {
  const HandwrittenSignatureWidget({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _HandwrittenSignatureWidgetState();
}

class _HandwrittenSignatureWidgetState
    extends State<HandwrittenSignatureWidget> {
  // 记录一次 不间断的手势路径 即记录一次 笔画
  Path? _path;

  // 在一次不间断的移动过程中 记录上一坐标点 用于在前后2点之间绘制贝塞尔曲线
  Offset? _previousOffset;

  // 记录所有的笔画 可拼凑成完整字
  final List<Path?> _pathList = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: GestureDetector(
        //手解除到屏幕，在开始移动了
        onPanStart: (details) {
          // 获取当前的坐标
          var position = details.localPosition;
          // 每次重新开始时就是新的Path对象
          _path = Path()..moveTo(position.dx, position.dy);
          _previousOffset = position;
        },
        //持续移动中
        onPanUpdate: (details) {
          // 获取当前的坐标
          var position = details.localPosition;
          var dx = position.dx;
          var dy = position.dy;

          final previousOffset = _previousOffset;
          //如果没有上一坐标点
          if (previousOffset == null) {
            _path?.lineTo(dx, dy);
          } else {
            var previousDx = previousOffset.dx;
            var previousDy = previousOffset.dy;
            // 已贝塞尔曲线的方式连线
            _path?.quadraticBezierTo(
              previousDx,
              previousDy,
              (previousDx + dx) / 2,
              (previousDy + dy) / 2,
            );
          }
          _previousOffset = position;
        },
        // 手停止了移动 离开了屏幕
        onPanEnd: (details) {
          // 记录笔画，然后清空临时变量
          _pathList.add(_path);
          _previousOffset = null;
          _path = null;
        },
        child:  CustomPaint(
          size: Size.infinite,
          painter: SignaturePainter(_pathList, _path),
        ),
      ),
    );
  }
}
class SignaturePainter extends CustomPainter {
  // 绘制签名需要 历史的笔画
  final List<Path?> pathList;

  // 当前正在写 的笔画
  final Path? currentPath;

  SignaturePainter(this.pathList, this.currentPath);

  // 设置画笔的属性
  final _paint = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round // 线条两端的形状
    ..strokeJoin = StrokeJoin.round // 2条线段连接处的形状
    ..strokeWidth = 2 //线宽
    ..isAntiAlias = true; //抗锯齿

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制以前写过的笔画
    for (Path? path in pathList) {
      _drawLine(canvas, path);
    }
    // 绘制当前正在写的笔画
    _drawLine(canvas, currentPath);
  }

  void _drawLine(Canvas canvas, Path? path) {
    if (path == null) return;
    canvas.drawPath(path, _paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
