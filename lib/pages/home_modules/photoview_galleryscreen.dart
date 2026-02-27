import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
class PhotoViewGalleryScreen extends StatefulWidget {
  List images=[];
  int index=0;
  PageController? controller;

  PhotoViewGalleryScreen({Key? key,
    required this.images,
    required this.index,
    this.controller,}) : super(key: key){
    controller=PageController(initialPage: index);
  }

  @override
  _PhotoViewGalleryScreenState createState() => _PhotoViewGalleryScreenState();
}

class _PhotoViewGalleryScreenState extends State<PhotoViewGalleryScreen> {

  int currentIndex=0;

  ExtendedPageController? controller;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    currentIndex=widget.index;

    controller = ExtendedPageController(initialPage:widget.index);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: (){
                Get.back();
              },
              child: Container(
                  child: ExtendedImageGesturePageView.builder(
                    controller:controller,
                    itemBuilder: (BuildContext context, int index) {
                      var item = widget.images[index];
                      Widget image = ExtendedImage.network(
                        item,
                        mode: ExtendedImageMode.gesture,
                        initGestureConfigHandler: (state){
                          return GestureConfig(
                            minScale: 0.9,
                            animationMinScale: 0.7,
                            maxScale: 3.0,
                            animationMaxScale: 3.5,
                            speed: 1.0,
                            inertialSpeed: 100.0,
                            initialScale: 1.0,
                            inPageView: true,
                            initialAlignment: InitialAlignment.center,
                          );
                        },
                      );
                      // image = Container(
                      //   height: 50,
                      //   width: Get.width,
                      //   padding: EdgeInsets.all(5.0),
                      //   child: image,
                      // );
                      // if (index == currentIndex) {
                      //   return Hero(
                      //     tag: 'imageHero',
                      //     child: image,
                      //   );
                      // } else {
                      //   return image;
                      // }
                      return Container(
                          width: Get.width,
                          height: 100,
                          child: Center(child: Hero(tag: 'imageHero', child: image)));
                    },
                    itemCount: widget.images.length,
                    onPageChanged: (int index) {
                      currentIndex = index;
                      setState(() {

                      });
                      // rebuild.add(index);
                    },
                    scrollDirection: Axis.horizontal,
                  )
              ),
            ),
          ),
          Positioned(//图片index显示
            top: MediaQuery.of(context).padding.top+15,
            width: MediaQuery.of(context).size.width,
            child: Center(
              child: Text("${currentIndex+1}/${widget.images.length}",style: TextStyle(color: Colors.white,fontSize: 16)),
            ),
          ),
          Positioned(//右上角关闭按钮
            right: 10,
            top: MediaQuery.of(context).padding.top,
            child: IconButton(
              icon: Icon(Icons.close,size: 30,color: Colors.white,),
              onPressed: (){
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}