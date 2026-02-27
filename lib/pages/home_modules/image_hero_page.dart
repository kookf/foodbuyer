import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/services/address.dart';
import 'package:get/get.dart';
class ImageHeroPage extends StatefulWidget {

  String url;

  ImageHeroPage(this.url,{Key? key}) : super(key: key);

  @override
  State<ImageHeroPage> createState() => _ImageHeroPageState();
}

class _ImageHeroPageState extends State<ImageHeroPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: (){
         Navigator.pop(context);
        },
        child: Center(
          child: SizedBox(
            width: Get.width,
            height: 400,
            child: Center(
              child: Hero(
                tag: 'imageHero',
                child: Center(
                  child: CachedNetworkImage(

                    imageUrl: '${widget.url}',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
