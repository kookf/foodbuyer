import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'dart:io';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import '../../../../common/colors.dart';
import '../../../../common/foodbuyer_colors.dart';
import '../../../../components/tag_inputfield.dart';
import '../../../../lang/message.dart';
import 'package:get/utils.dart';
import 'package:get/route_manager.dart';
import 'package:file_picker/file_picker.dart';

import '../../home_modules/post_cate_modules/post_cate_page.dart';
import '../../login_modules/cate_modules/cate_page.dart';

// Simple Media class to replace image_pickers Media
class Media {
  String? path;
}

class EditPostPage extends StatefulWidget {
  int? id;
  String? title;
  String? body;
  String? cate_ids;
  String? imagePath;
  var cate_names;
  var restype;
  var is_product;
  var price;
  var titleEn;
  var unit;

  EditPostPage(
      {this.is_product,
      this.id,
      this.restype,
      this.title,
      this.body,
      this.cate_ids,
      this.imagePath,
      this.cate_names,
      this.price,
      this.titleEn,
      this.unit,
      Key? key})
      : super(key: key);

  @override
  State<EditPostPage> createState() => _EditPostPageState();
}

class _EditPostPageState extends State<EditPostPage> {
  // String filePath = '';

  requestDataWithUpDate(var res) async {
    var params = {
      'title': _titleController.text,
      'title_en': _entitleController.text,
      'unit': _unitController.text,
      'body': _bodyController.text,
      'cate_ids': cateIds,
      'is_product': widget.is_product,
      'res_type': resType,
      'res': res,
      'tag': tag,
      'id': widget.id,
      'price': _priceController.text,
      'res_link': resType == 4 ? _copyController.text : '',
    };
    var json =
        await DioManager().kkRequest(Address.postUpdate, bodyParams: params);
    if (json['code'] == 200) {
      Get.back(result: 'refresh');
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    }
  }

  /// 删除
  requestDataWithPostDelete(var post_id) async {
    var params = {
      'id': post_id,
    };
    var json =
        await DioManager().kkRequest(Address.postDelete, bodyParams: params);
    BotToast.showText(text: json['message']);
    Get.back(result: 'refresh');
  }

  /// 獲取文件地址
  Future<List> requestDataWithPath() async {
    List pathArr = [];

    imageArr.removeWhere((element) => element.path == 'images/photo_add.png');

    for (int i = 0; i < imageArr.length; i++) {
      MultipartFile multipartFile = MultipartFile.fromFileSync(
        '${imageArr[i].path}',
      );
      FormData formData = FormData.fromMap({
        'dir': 'image',
        'type': 'image',
        'file': multipartFile,
      });
      var json = await DioManager()
          .kkRequest(Address.upload, bodyParams: formData, isShowLoad: true);

      pathArr.add(
        json['data']['path'],
      );
    }

    return pathArr;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _titleController.text = widget.title!;
    // _entitleController.text
    _bodyController.text = widget.body!;
    _priceController.text = widget.price ?? '';
    _entitleController.text = widget.titleEn ?? '';
    _unitController.text = widget.unit ?? '';
    cateName = widget.cate_names.join(',');
    cateIds = widget.cate_ids!;
    resType = widget.restype!;

    res = widget.imagePath!;
    print('res=== ${Address.storage}/${res}');
    Media e = Media();
    e.path = 'images/photo_add.png';
    imageArr.insert(0, e);

    print('widget.restype ==== ${widget.restype}');

    /// 帖子管理1，商品管理2
  }

  String cateIds = '1';
  String tag = '';
  int resType = 0;

  /// 0 无 1 单图 2 多图 3 视频 4 視頻鏈接
  String res = '';
  String localImagePath = '';
  String cateName = I18nContent.pleaseSelectCategory.tr;

  // bool isProduct = false;

  final TextEditingController _copyController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final TextEditingController _entitleController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  /// 上传一張图片
  List<Media> imageArr = [];
  selectImages() async {
    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.path != null) {
          localImagePath = result.files.single.path!;
          Media media = Media();
          media.path = localImagePath;
          imageArr.insertAll(0, [media]);
          setState(() {});
        }
      } on Exception catch (e) {
        BotToast.showText(text: 'error: $e');
      }
      return;
    }

    try {
      List<AssetEntity>? resultList = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
          limitedPermissionOverlayPredicate: (permissionState) => false,
        ),
      );

      if (resultList != null && resultList.isNotEmpty) {
        File? file = await resultList[0].file;
        if (file != null) {
          localImagePath = file.path;
          Media media = Media();
          media.path = file.path;
          imageArr.insertAll(0, [media]);
          setState(() {});
        }
      }
    } on Exception catch (e) {
      BotToast.showText(text: 'error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
              onPressed: () {
                Get.defaultDialog(
                    title: I18nContent.hint.tr,
                    content: Text(I18nContent.areYouSureDeleteProduct.tr),
                    cancel: MaterialButton(
                      onPressed: () {
                        Get.back();
                      },
                      child: Text(I18nContent.searchCancel.tr),
                    ),
                    confirm: MaterialButton(
                      onPressed: () {
                        Get.back();
                        requestDataWithPostDelete(widget.id);
                      },
                      child: Text(
                        I18nContent.enterLabel.tr,
                        style: TextStyle(color: AppColor.themeColor),
                      ),
                    ));

                // requestDataWithPostDelete(widget.id);
              },
              child: Text(
                I18nContent.delete.tr,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(color: Colors.red),
              ))
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // res ==''?SizedBox():
            // Container(
            //     // color: Colors.yellowAccent,
            //     // height: 100,
            //     // width: 100,
            //     padding: EdgeInsets.only(left: 15),
            //     child:  GridView.builder(
            //         padding: const EdgeInsets.only(top: 5),
            //         shrinkWrap: true,
            //         physics: const NeverScrollableScrollPhysics(),
            //         gridDelegate:
            //         const SliverGridDelegateWithFixedCrossAxisCount(
            //             crossAxisCount: 3,
            //             crossAxisSpacing: 5,
            //             mainAxisSpacing: 5,
            //             childAspectRatio: 1),
            //         itemBuilder: (context, a) {
            //           return GestureDetector(
            //               onTap: (){
            //                 // if(imageArr.length==a+1){
            //                 //   Get.bottomSheet(Container(
            //                 //     height: 300,
            //                 //     color: Colors.white,
            //                 //     child: Column(
            //                 //       children: [
            //                 //         ListTile(
            //                 //           title: Text(I18nContent.selectAPicture.tr),
            //                 //           onTap: (){
            //                 //             Get.back();
            //                 //             resType = 1;
            //                 //             selectImages();
            //                 //           },
            //                 //           trailing: const Icon(Icons.arrow_forward_ios,size: 15,),
            //                 //         ),
            //                 //         ListTile(
            //                 //           onTap: (){
            //                 //             Get.back();
            //                 //             resType = 2;
            //                 //             selectMultipleImage();
            //                 //           },
            //                 //           title: Text(I18nContent.selectMultipleImages.tr),
            //                 //           trailing: const Icon(Icons.arrow_forward_ios,size: 15,),
            //                 //         ),
            //                 //         // ListTile(
            //                 //         //   onTap: (){
            //                 //         //     // Get.back();
            //                 //         //     resType = 3;
            //                 //         //     BotToast.showText(text: '暫時不能上傳視頻');
            //                 //         //     return;
            //                 //         //     selectVideo();
            //                 //         //   },
            //                 //         //   title: Text(I18nContent.selectVideo.tr),
            //                 //         //   trailing: const Icon(Icons.arrow_forward_ios,size: 15,),
            //                 //         // ),
            //                 //         ListTile(
            //                 //           onTap: (){
            //                 //             Get.back();
            //                 //             resType = 4;
            //                 //             selectImages();
            //                 //           },
            //                 //           title: Text(I18nContent.uploadAVideoLinkMainImage.tr),
            //                 //           trailing: const Icon(Icons.arrow_forward_ios,size: 15,),
            //                 //         ),
            //                 //         MaterialButton(onPressed: (){
            //                 //           Get.back();
            //                 //         },color: kDTCloud700,
            //                 //           minWidth: Get.width-50,height: 45,
            //                 //           child: Text(I18nContent.searchCancel.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            //                 //               color: Colors.white
            //                 //           ),),
            //                 //         ),
            //                 //       ],
            //                 //     ),
            //                 //   ));
            //                 // }else{
            //                 //   List<String?> path = imageArr.map((e) => e.path).toList();
            //                 //
            //                 //   path.removeWhere((element) => element=='images/photo_add.png');
            //                 //   ImagePickers.previewImages(path, a);
            //                 // }
            //               },
            //               child:Stack(
            //                 fit: StackFit.expand,
            //                 // alignment: Alignment.bottomRight,
            //                 children: [
            //                   Container(
            //                     color: Colors.white,
            //                     child: CachedNetworkImage(imageUrl: '${Address.storage}/${widget.imagePath?.split(',')[a]}',
            //                       fit: BoxFit.cover,
            //                     )
            //                   ),
            //                   // GestureDetector(
            //                   //   onTap: (){
            //                   //     Get.defaultDialog(
            //                   //       title: I18nContent.hint.tr,
            //                   //       content:  Text(I18nContent.doYouWantDeleteTheCurrentPicture.tr),
            //                   //       cancel: MaterialButton(onPressed: (){
            //                   //         Get.back();
            //                   //       },child: Text(I18nContent.searchCancel.tr,style: Theme.of(context).textTheme.titleSmall!.copyWith(
            //                   //
            //                   //       ),),),
            //                   //       confirm: MaterialButton(onPressed: (){
            //                   //         imageArr.removeAt(a);
            //                   //         Get.back();
            //                   //         setState(() {
            //                   //
            //                   //         });
            //                   //       },
            //                   //         child: Text(I18nContent.enterLabel.tr,style: Theme.of(context).textTheme.titleSmall!.copyWith(
            //                   //             color: Colors.red
            //                   //         ),),
            //                   //       ),
            //                   //     );
            //                   //   },
            //                   //   child: Align(
            //                   //     alignment: Alignment.bottomRight,
            //                   //     child:Container(
            //                   //       decoration: const BoxDecoration(
            //                   //           color: Colors.red,
            //                   //           borderRadius: BorderRadius.all(Radius.circular(10))
            //                   //       ),
            //                   //       height: 20,
            //                   //       width: 20,
            //                   //       child: Image.asset('images/delete.png',
            //                   //         width: 10,height: 10,color:
            //                   //         Colors.white,scale: 15,),
            //                   //     ),
            //                   //   ),
            //                   // )
            //                 ],
            //               )
            //           );
            //         },itemCount:widget.imagePath?.split(',').length??0),
            //   ),
            Expanded(
                child: Form(
              child: ListView(
                padding: const EdgeInsets.only(left: 15, right: 15),
                children: [
                  Container(
                      color: Colors.white,
                      width: Get.width,
                      padding:
                          const EdgeInsets.only(left: 0, top: 10, right: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            I18nContent.selectPicture.tr,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(
                            height: 15,
                          ),

                          GestureDetector(
                            onTap: () {
                              selectImages();
                            },
                            child: Container(
                              width: 150,
                              height: 150,
                              child: localImagePath != ''
                                  ? Image.file(File(localImagePath),
                                      fit: BoxFit.cover)
                                  : res == ''
                                      ? Image.asset('images/photo_add.png')
                                      : CachedNetworkImage(
                                          imageUrl:
                                              '${Address.storage}/${res}'),
                            ),
                          )

                          // Padding(
                          //   padding:EdgeInsets.only(left: 8,top: 10,bottom: 10),
                          //   child: Text(I18nContent.notePictures.tr,),
                          // )
                        ],
                      )),

                  resType == 4
                      ? TextField(
                          controller: _copyController,
                          onChanged: (value) {
                            print(GetUtils.isURL(value));
                            if (GetUtils.isURL(value) == false) {
                              BotToast.showText(text: '請輸入正確的地址');
                              _copyController.text = '';
                            }
                          },
                          decoration: InputDecoration(
                              labelText:
                                  I18nContent.enterYouTubeVideoAddress.tr,
                              suffixIcon: IconButton(
                                onPressed: () async {
                                  ClipboardData? data = await Clipboard.getData(
                                      Clipboard.kTextPlain);
                                  if (data != null) {
                                    setState(() {
                                      if (GetUtils.isURL(data.text!) == false) {
                                        BotToast.showText(text: '請輸入正確的地址');
                                        _copyController.text = '';
                                        return;
                                      }
                                      _copyController.text = data.text ?? '';
                                    });
                                  }
                                },
                                icon: Icon(Icons.copy),
                                color: Colors.red,
                              )),
                        )
                      : SizedBox(),
                  Container(
                    height: 45,
                    child: TextFormField(
                      controller: _titleController,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: resType == 4
                              ? I18nContent.pleaseFillinTheVideoTitle.tr
                              : I18nContent.pleaseFillInTheTitle.tr,
                          errorBorder: InputBorder.none),
                    ),
                  ),

                  Container(
                    height: 0.5,
                    color: kDTCloudGray,
                  ),

                  Container(
                    height: 45,
                    child: TextFormField(
                      controller: _entitleController,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: resType == 4
                              ? I18nContent.pleaseFillinTheVideoTitle.tr
                              : I18nContent.pleaseFillInTheEnTitle.tr,
                          errorBorder: InputBorder.none),
                    ),
                  ),
                  Container(
                    height: 0.5,
                    color: kDTCloudGray,
                  ),

                  widget.restype == 1
                      ? SizedBox()
                      : Container(
                          height: 45,
                          child: TextFormField(
                            controller: _unitController,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: I18nContent.pleaseEnterUnit.tr,
                                errorBorder: InputBorder.none),
                          ),
                        ),
                  Container(
                    height: 0.5,
                    color: kDTCloudGray,
                  ),

                  Container(
                    height: 100,
                    child: TextField(
                      controller: _bodyController,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: I18nContent.pleaseFillTheContent.tr,
                      ),
                      maxLines: 5,
                    ),
                  ),
                  Container(
                    height: 0.5,
                    color: kDTCloudGray,
                  ),

                  GestureDetector(
                    onTap: () async {
                      Get.bottomSheet(Container(
                        height: 100,
                        width: Get.width,
                        color: Colors.white,
                        child: Column(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () async {
                                  Get.back();

                                  var data = await Get.to(CatePage(3));
                                  if (data != null) {
                                    print('data === = ${data}');

                                    cateName = data['name'].join(',');
                                    cateIds = data['cate'].join(',');
                                    // cateName = data['cateName'];
                                    // cateId = data['cateId'];
                                    setState(() {});
                                  }
                                },
                                child: Text(I18nContent.articleCategory.tr),
                              ),
                            )
                          ],
                        ),
                      ));
                    },
                    child: Container(
                      color: Colors.transparent,
                      height: 55,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${cateName}',
                              maxLines: 2,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 15,
                          ),
                        ],
                      ),
                    ),
                  ),

                  Container(
                    height: 0.5,
                    color: kDTCloudGray,
                  ),

                  // Container(
                  //   margin: EdgeInsets.only(top: 15),
                  //   height: 0.5,
                  //   color: kDTCloudGray,
                  // ),
                  widget.restype == 1
                      ? SizedBox()
                      : Container(
                          margin: EdgeInsets.only(top: 10),
                          height: 65,
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType:
                                TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: <TextInputFormatter>[
                              LengthLimitingTextInputFormatter(7),
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            decoration: InputDecoration(
                              labelText: I18nContent.price.tr,
                              prefixText: 'HK',
                              // border: OutlineInputBorder(),
                              // errorBorder: OutlineInputBorder(
                              //
                              // )
                            ),
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter a price';
                              }
                              // 可以添加其他自定义验证逻辑，例如检查是否是有效的价格格式
                              return null;
                            },
                          ),
                        ),

                  // Container(
                  //   margin: EdgeInsets.only(top: 15),
                  //   height: 0.5,
                  //   color: kDTCloudGray,
                  // ),
                  SizedBox(
                    height: 15,
                  ),
                  TagInputField(
                    onTagsChanged: (List<String> value) {
                      print(value);
                      tag = value.join(',');
                    },
                  ),

                  const SizedBox(
                    height: 15,
                  ),
                ],
              ),
            )),
            Container(
              height: 55,
              child: Center(
                child: MaterialButton(
                  onPressed: () {
                    if (_titleController.text.isEmpty ||
                        _bodyController.text.isEmpty) {
                      BotToast.showText(text: '請輸入詳細內容');
                      return;
                    }
                    // if(cateIds =='-1'){
                    //   BotToast.showText(text: '請選擇一個類別');
                    //   return;
                    // }
                    requestDataWithPath().then((value) {
                      if (value.isEmpty) {
                        requestDataWithUpDate(res);
                      } else {
                        requestDataWithUpDate(value.join(','));
                      }
                    });
                  },
                  color: kDTCloud700,
                  minWidth: Get.width - 80,
                  height: 45,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(22))),
                  child: Text(
                    I18nContent.sendRequest.tr,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
