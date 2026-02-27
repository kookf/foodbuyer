import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:bubble_tab_indicator/bubble_tab_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/filter_search_module/supplier_info_model.dart';
import 'package:food_buyer/pages/mine_modules/cate_product_model.dart';
import 'package:food_buyer/pages/mine_modules/updata_cate_modules/updata_cate_page.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'dart:io';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:get/utils.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../common/colors.dart';
import '../../common/foodbuyer_colors.dart';
import '../../components/not_data_page.dart';
import '../../services/address.dart';
import '../../services/dio_manager.dart';
import '../../utils/event_utils.dart';
import '../../utils/time_ago.dart';
import '../home_modules/home_detail_page.dart';
import '../home_modules/home_model.dart';
import 'account_profile_page.dart';
import 'package:dio/dio.dart';
import 'package:get/route_manager.dart';

import 'cate_post_model.dart';

class SupplierDetailPage extends StatefulWidget {
  SupplierDetailPage({Key? key}) : super(key: key);

  @override
  State<SupplierDetailPage> createState() => _SupplierDetailPageState();
}

final List<String> _tabs = <String>[
  I18nContent.product,
  I18nContent.post,
  I18nContent.about,
];
TabController? tabController;
TabController? cateProductTabController;
TabController? catePostTabController;

class _SupplierDetailPageState extends State<SupplierDetailPage>
    with TickerProviderStateMixin {
  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  int selectIndex = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tabController = TabController(length: _tabs.length, vsync: this);

    requestDataWithCateProduct();
    requestDataWithProfile();
    requestDataWithCatePost();
    // requestDataWithProductList();
  }

  bool remarkIsEdit = false;
  bool haiwaiIsEdit = false;
  bool gerenIsEdit = false;
  bool qiyeIsEdit = false;

  TextEditingController remarkController = TextEditingController();
  TextEditingController supplierNameController = TextEditingController();
  TextEditingController nameController = TextEditingController();

  CateProductModel? _cateProductModel;
  requestDataWithCateProduct() async {
    var params = {
      'page': 1,
      'page_size': 2000,
      'user_id': await PersistentStorage().getStorage('id'),
    };
    var json =
        await DioManager().kkRequest(Address.cateProduct, bodyParams: params);
    CateProductModel model = CateProductModel.fromJson(json);

    model.data!.list!.insert(0, CateProductList(cateName: '全部', cateId: ''));

    _cateProductModel = model;

    cateProductTabController =
        TabController(length: model.data!.list!.length, vsync: this);

    setState(() {});
  }

  CatePostModel? _catePostModel;
  requestDataWithCatePost() async {
    var params = {
      'page': 1,
      'page_size': 2000,
      'user_id': await PersistentStorage().getStorage('id'),
    };
    var json =
        await DioManager().kkRequest(Address.catePost, bodyParams: params);
    CatePostModel model = CatePostModel.fromJson(json);

    model.data!.list!.insert(0, CatePostList(cateName: '全部', cateId: ''));

    _catePostModel = model;

    catePostTabController =
        TabController(length: model.data!.list!.length, vsync: this);

    setState(() {});
  }

  /// 获取个人信息
  ProfileModel? profileModel;
  requestDataWithProfile() async {
    var json = await DioManager().kkRequest(
      Address.supplierProfile,
    );
    ProfileModel model = ProfileModel.fromJson(json);
    profileModel = model;
    // companyController.text = '${profileModel?.data?.name ?? '暫無'}';
    // nicknameController.text = '${profileModel?.data?.nickName}';
    // emailController.text = '${profileModel?.data?.email}';
    supplierNameController.text = profileModel!.data!.supplier_name!;

    requestDataWithProductList();
    setState(() {});
  }

  /// 修改bg
  ///
  requestDataWtihUpdataBg(var profile_bg) async {
    var params = {
      'profile_bg': profile_bg,
    };
    var json = await DioManager()
        .kkRequest(Address.userUpdateProfileBg, bodyParams: params);
    requestDataWithProfile();
  }

  /// 修改信息
  requestDataWithUserSave(
      {var accept_overseas,
      var accept_individual,
      var accept_enterprise,
      String? br_file,
      var bg}) async {
    var params = {
      // 'nick_name': nickNameController.text,
      'introduce': remarkController.text,
      'phone': profileModel?.data?.phone,
      'phone_pfx': '',
      'accept_overseas': accept_overseas,
      'accept_individual': accept_individual,
      'accept_enterprise': accept_enterprise,
      'cate_ids': '',
      'br_file': br_file,
      'bg': bg,
    };
    var json =
        await DioManager().kkRequest(Address.supplierSave, bodyParams: params);

    if (json['code'] == 200) {
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    } else {
      BotToast.showText(text: json['message']);
    }
    EventBusUtil.fire('menuRefresh');
    requestDataWithProfile();
  }

  ///上传头像
  requestDataWithUploadAvatar(avatar) async {
    var params = {'avatar': avatar};
    var json =
        await DioManager().kkRequest(Address.updateAvatar, bodyParams: params);
    if (json['code'] == 200) {
      BotToast.showText(text: '上传成功');
      requestDataWithProfile();

      EventBusUtil.fire('menuRefresh');
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  /// 上传頭像
  selectImages() async {
    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.path != null) {
          requestDataWithPath([result.files.single.path]).then((json1) {
            requestDataWithUploadAvatar(
              json1['data']['path'],
            );
          });
        }
      } on Exception catch (e) {
        print('Error picking images: $e');
      }
      return;
    }

    List<AssetEntity>? resultList;
    try {
      resultList = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
          limitedPermissionOverlayPredicate: (permissionState) => false,
        ),
      );
    } on Exception catch (e) {
      print('Error picking images: $e');
    }

    if (resultList != null && resultList.isNotEmpty) {
      File? file = await resultList[0].file;
      if (file != null) {
        requestDataWithPath([file.path]).then((json1) {
          requestDataWithUploadAvatar(
            json1['data']['path'],
          );
        });
      }
      setState(() {});
    }
  }

  /// 上傳bg
  selectImagesBg() async {
    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.path != null) {
          requestDataWithPath([result.files.single.path]).then((json1) {
            requestDataWtihUpdataBg(json1['data']['path']);
          });
        }
      } on Exception catch (e) {
        print('Error picking images: $e');
      }
      return;
    }

    List<AssetEntity>? resultList;
    try {
      resultList = await AssetPicker.pickAssets(
        context,
        pickerConfig: AssetPickerConfig(
          limitedPermissionOverlayPredicate: (permissionState) => false,
        ),
      );
    } on Exception catch (e) {
      print('Error picking images: $e');
    }

    if (resultList != null && resultList.isNotEmpty) {
      File? file = await resultList[0].file;
      if (file != null) {
        requestDataWithPath([file.path]).then((json1) {
          requestDataWtihUpdataBg(json1['data']['path']);
        });
      }
      setState(() {});
    }
  }

  /// 獲取文件地址
  Future requestDataWithPath(var value) async {
    MultipartFile multipartFile = MultipartFile.fromFileSync(
      '${value[0].path}',
    );
    FormData formData = FormData.fromMap({
      'dir': 'image',
      'type': 'image',
      'file': multipartFile,
    });
    var json =
        await DioManager().kkRequest(Address.upload, bodyParams: formData);
    return json;
  }

  Future requestDataWithFilePath(var value) async {
    print('value audio ==== ${value}');

    MultipartFile multipartFile = MultipartFile.fromFileSync(
      '${value[0].path}',
      // filename: 'fileName.${value[0].path.split('.').last}',
    );
    FormData formData = FormData.fromMap({
      'dir': '',
      'type': 'file',
      'file': multipartFile,
    });
    var json =
        await DioManager().kkRequest(Address.upload, bodyParams: formData);
    return json;
  }

  /// 發送文件
  uploadFile() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);

    requestDataWithFilePath(result?.files).then((json1) {
      // var params = {
      //   'msg': json1['data']['path'],
      //   'type': 3,
      //   'file_name': json1['data']['file_name'],
      // };
      //
      // List fileArr = [];
      // if(profileModel?.data?.br_file != ''){
      //   fileArr.add(profileModel?.data?.br_file);
      // }
      // fileArr.add(json1['data']['path']);
      //
      // requestDataWithUserSave(br_file: fileArr.join(','));

      String path = json1['data']['path'];
      Get.defaultDialog(
        title: I18nContent.pleaseEnterFileName.tr,
        content: Column(
          children: [
            Center(
              child: Container(
                padding: EdgeInsets.only(left: 5),
                alignment: Alignment.center,
                width: Get.width - 50,
                height: 40,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        offset: Offset(0, 0),
                        blurRadius: 3,
                        spreadRadius: 1,
                      ),
                    ]),
                child: TextField(
                  autofocus: true,
                  controller: nameController..text = 'file',
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: I18nContent.pleaseEnterFileName.tr,
                    hintStyle: TextStyle(fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
        confirm: MaterialButton(
          onPressed: () {
            if (nameController.text.isEmpty) {
              // BotToast.showText(text: '');
              return;
            }
            requestDataWithUpfile(path, nameController.text);
            Get.back();
          },
          child: Text(I18nContent.enterLabel.tr),
        ),
        cancel: MaterialButton(
          onPressed: () {
            Get.back();
          },
          child: Text(I18nContent.searchCancel.tr),
        ),
      );

      requestDataWithProfile();
    });
  }

  List dataArr = [];
  int page = 1;

  requestDataWithProductList({var cate_id = ''}) async {
    var params = {
      'supplier_id': profileModel?.data?.supplier_id,
      'page': page,
      'page_size': 2000,
      'cate_id': cate_id,
      'keyword': productSearch.text,
    };
    var json = await DioManager()
        .kkRequest(Address.supplierProductList, params: params);
    HomeModel model = HomeModel.fromJson(json);
    if (page == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    setState(() {});
  }

  List dataPostArr = [];
  int postPage = 1;
  requestDataWithPostList({var cate_id}) async {
    var params = {
      'supplier_id': profileModel?.data?.supplier_id,
      'page': postPage,
      'page_size': 2000,
      'cate_id': cate_id,
      'keyword': postSearch.text
    };
    var json =
        await DioManager().kkRequest(Address.supplierPostList, params: params);
    HomeModel model = HomeModel.fromJson(json);
    if (page == 1) {
      dataPostArr.clear();
      dataPostArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataPostArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    setState(() {});
  }

  /// 上傳文件
  requestDataWithUpfile(var url, var name) async {
    var params = {
      'url': url,
      'name': name,
    };
    var json = await DioManager()
        .kkRequest(Address.supplierFileAdd, bodyParams: params);
    requestDataWithProfile();
  }

  /// 刪除文件
  requestDataWithDeleteFile(var index) async {
    var params = {
      'index': index,
    };
    var json = await DioManager()
        .kkRequest(Address.supplierFileDelete, bodyParams: params);
    requestDataWithProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(I18nContent.accountProfile.tr),
          actions: [
            // TextButton(onPressed: (){
            //   Get.to(UpdateCatePage());
            // }, child: Text('修改分類'))
          ],
        ),
        body: NestedScrollView(
            headerSliverBuilder:
                (BuildContext context, bool innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                    child: Container(
                  // decoration: profileModel?.data?.bg==''?const BoxDecoration(
                  //   image: DecorationImage(
                  //       image: AssetImage('images/ic_mine_bg.png'),
                  //       fit: BoxFit.cover
                  //   )
                  // ):BoxDecoration(
                  //   image: DecorationImage(
                  //     image: NetworkImage('${Address.storage}/${profileModel?.data?.bg}'),
                  //       fit: BoxFit.cover,
                  //   ),
                  // ),
                  child: Stack(
                    fit: StackFit.loose,
                    children: [
                      profileModel?.data?.bg == '' ||
                              profileModel?.data?.bg == null
                          ? Image.asset(
                              'images/ic_mine_bg.png',
                              height: 230,
                              width: Get.width,
                              fit: BoxFit.cover,
                            )
                          : CachedNetworkImage(
                              imageUrl:
                                  '${Address.storage}/${profileModel?.data?.bg}',
                              height: 230,
                              width: Get.width,
                              fit: BoxFit.cover,
                            ),
                      GestureDetector(
                        onTap: () {
                          print('123');
                        },
                        child: Container(
                          height: 230,
                          color: Colors.black.withOpacity(0.5),
                          width: double.infinity,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Container(
                          padding: EdgeInsets.only(top: 100),
                          width: Get.width,
                          alignment: Alignment.center,
                          color: Colors.transparent,
                          height: 230,
                          child: TextField(
                            enabled: false,
                            controller: supplierNameController,
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                            ),
                            onSubmitted: (value) {
                              requestDataWithUserSave();
                            },
                          )
                          // Text('${profileModel?.data?.supplier_name}',
                          //   style: Theme.of(context).textTheme.headlineSmall,),
                          ),
                      Container(
                        padding: EdgeInsets.only(bottom: 25),
                        height: 230,
                        alignment: Alignment.bottomCenter,
                        child: Text(
                          '${profileModel?.data?.supplier_location ?? ''}',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall!
                              .copyWith(color: kDTCloudGray),
                        ),
                      ),
                      MaterialButton(
                        // behavior: HitTestBehavior.opaque,
                        // onTap: (){
                        //   selectImages();
                        // },
                        onPressed: () {
                          print('11');
                          selectImages();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MaterialButton(
                              onPressed: () {},
                              child: Text('          '),
                            ),
                            Container(
                              color: Colors.transparent,
                              padding: EdgeInsets.only(top: 15),
                              alignment: Alignment(0, 0.2),
                              child: Container(
                                height: 120,
                                width: 120,
                                decoration: const BoxDecoration(
                                  color: kDTCloud50,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(60)),
                                ),
                                clipBehavior: Clip.hardEdge,
                                child: CachedNetworkImage(
                                  imageUrl: '${Address.storage}/'
                                      '${profileModel?.data?.avatar}',
                                  fit: BoxFit.cover,
                                  progressIndicatorBuilder:
                                      (context, url, downloadProgress) =>
                                          CircularProgressIndicator(
                                              value: downloadProgress.progress),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            ),
                            // SizedBox(width: 15,),
                            TextButton(
                              onPressed: () {
                                selectImagesBg();
                              },
                              child: Text(
                                I18nContent.modifyBackImage.tr,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                        color: Colors.white, fontSize: 11),
                              ),
                            )
                          ],
                        ),
                      ),
                      // Container(
                      //   margin: const EdgeInsets.only(left: 35, right: 35,top: 25),
                      //   child: MaterialButton(
                      //     onPressed: () {
                      //
                      //     },
                      //     shape: const RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.all(Radius.circular(30)),
                      //     ),
                      //     color: kDTCloud700,
                      //     height: 55,
                      //     child: Text(
                      //       I18nContent.goToProfile.tr,
                      //       style: const TextStyle(color: Colors.white),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                )),
                _buildStickBox(),
              ];
            },
            body: selectIndex == 0
                ? productList()
                : selectIndex == 1
                    ? postList()
                    : aboutList()));
  }

  /// 供應商簡介
  Widget aboutList() {
    return Container(
      // height: 55,
      padding: EdgeInsets.all(5),
      // margin: EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25),
            child: Row(
              children: [
                Text(
                  I18nContent.about.tr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () {
                    remarkIsEdit = !remarkIsEdit;
                    if (remarkIsEdit == false) {
                      requestDataWithUserSave();
                    }
                    setState(() {});
                  },
                  icon: Image.asset(
                    'images/ic_edit.png',
                    width: 20,
                    height: 20,
                  ),
                )
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.only(left: 15),
            margin: EdgeInsets.only(left: 15, right: 15, top: 5),
            decoration: BoxDecoration(
              border: Border.all(width: 0.5, color: kDTCloudGray),
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
            // height: 115,
            child: TextField(
              autofocus: remarkIsEdit,
              enabled: remarkIsEdit,
              controller: remarkController
                ..text = '${profileModel?.data?.introduce ?? '暫無'}',
              maxLines: 4,
              textInputAction: TextInputAction.done,
              onSubmitted: (value) {
                requestDataWithUserSave();
              },
              decoration:
                  InputDecoration(hintText: '', border: InputBorder.none),
            ),
          ),

          // Padding(
          //   padding: const EdgeInsets.only(left: 25,top: 20),
          //   child: Text(I18nContent.emailAddressLabel.tr,style: Theme.of(context).textTheme.headlineSmall,),
          // ),
          //
          // Padding(padding: EdgeInsets.only(left: 25,right: 15),
          //   child: Text('${profileModel?.data?.email??'暫無'}',
          //     style: Theme.of(context).textTheme.titleLarge!.copyWith(
          //         color: kDTCloudGray,fontSize: 16
          //     ),),
          // ),

          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15),
            child: Row(
              children: [
                Text(
                  I18nContent.overseasService.tr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () {
                    haiwaiIsEdit = !haiwaiIsEdit;
                    setState(() {});
                  },
                  icon: Image.asset(
                    'images/ic_edit.png',
                    width: 20,
                    height: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 15),
            child: Row(
              children: [
                haiwaiIsEdit == false
                    ? const SizedBox()
                    : GestureDetector(
                        onTap: () {
                          if (profileModel?.data?.accept_overseas == 0) {
                            requestDataWithUserSave(accept_overseas: 1);
                          } else {
                            requestDataWithUserSave(accept_overseas: 0);
                          }
                        },
                        child: profileModel?.data?.accept_overseas == 0
                            ? Image.asset(
                                'images/ic_check.png',
                                width: 20,
                                height: 20,
                              )
                            : Image.asset(
                                'images/ic_cate_check.png',
                                width: 20,
                                height: 20,
                              ),
                      ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  I18nContent.acceptOverseasBusiness.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(color: kDTCloudGray, fontSize: 16),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15),
            child: Row(
              children: [
                Text(
                  I18nContent.acceptanceOfIndividualBuyer.tr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () {
                    gerenIsEdit = !gerenIsEdit;
                    setState(() {});
                  },
                  icon: Image.asset(
                    'images/ic_edit.png',
                    width: 20,
                    height: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 15),
            child: Row(
              children: [
                gerenIsEdit == false
                    ? const SizedBox()
                    : GestureDetector(
                        onTap: () {
                          if (profileModel?.data?.accept_individual == 0) {
                            requestDataWithUserSave(accept_individual: 1);
                          } else {
                            requestDataWithUserSave(accept_individual: 0);
                          }
                        },
                        child: profileModel?.data?.accept_individual == 0
                            ? Image.asset(
                                'images/ic_check.png',
                                width: 20,
                                height: 20,
                              )
                            : Image.asset(
                                'images/ic_cate_check.png',
                                width: 20,
                                height: 20,
                              ),
                      ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  I18nContent.acceptanceOfIndividualBuyer.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(color: kDTCloudGray, fontSize: 16),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15),
            child: Row(
              children: [
                Text(
                  I18nContent.acceptanceOfEnterpriseBuyer.tr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () {
                    qiyeIsEdit = !qiyeIsEdit;
                    setState(() {});
                  },
                  icon: Image.asset(
                    'images/ic_edit.png',
                    width: 20,
                    height: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 15),
            child: Row(
              children: [
                qiyeIsEdit == false
                    ? SizedBox()
                    : GestureDetector(
                        onTap: () {
                          if (profileModel?.data?.accept_enterprise == 0) {
                            requestDataWithUserSave(accept_enterprise: 1);
                          } else {
                            requestDataWithUserSave(accept_enterprise: 0);
                          }
                        },
                        child: profileModel?.data?.accept_enterprise == 0
                            ? Image.asset(
                                'images/ic_check.png',
                                width: 20,
                                height: 20,
                              )
                            : Image.asset(
                                'images/ic_cate_check.png',
                                width: 20,
                                height: 20,
                              ),
                      ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  I18nContent.acceptanceOfEnterpriseBuyer.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(color: kDTCloudGray, fontSize: 16),
                ),
              ],
            ),
          ),

          // Padding(
          //   padding: const EdgeInsets.only(left: 20,top: 15),
          //   child: Row(
          //     children: [
          //       Text(I18nContent.phoneLabel.tr,style: Theme.of(context).textTheme.headlineSmall,),
          //       Opacity(
          //         // visible: false,
          //         opacity: 0,
          //         child: IconButton(onPressed: (){
          //           remarkIsEdit =! remarkIsEdit;
          //           setState(() {
          //
          //           });
          //         }, icon: Image.asset('images/ic_edit.png',width: 20,height: 20,),),
          //       )
          //
          //     ],
          //   ),
          // ),
          // Padding(
          //   padding: EdgeInsets.only(left: 20,right: 15),
          //   child: Row(
          //     children: [
          //       const SizedBox(width: 5,),
          //       GestureDetector(
          //         onTap: ()async{
          //           String url ='tel:${profileModel?.data?.contact_number}';
          //            if (await canLaunchUrlString(url)) {
          //              await launchUrlString(url);
          //            }else {
          //              BotToast.showText(text: '此手機暫不支持');
          //           throw 'Could not launch $url';
          //         }},
          //         child: Text('${profileModel?.data?.contact_number}',style: Theme.of(context).
          //         textTheme.titleLarge!.copyWith(
          //             color: kDTCloudGray,fontSize: 16
          //         ),),
          //       ),
          //     ],
          //   ),
          // ),

          Padding(
            padding: const EdgeInsets.only(
              left: 20,
              top: 15,
              bottom: 15,
            ),
            child: Row(
              children: [
                Text(
                  I18nContent.files.tr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                // IconButton(onPressed: (){
                //
                //   setState(() {
                //
                //   });
                // }, icon: Image.asset('images/ic_edit.png',width: 20,height: 20,),),
                const SizedBox(
                  width: 15,
                ),
                GestureDetector(
                  onTap: () {
                    uploadFile();
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                      color: kDTCloud700,
                    ),
                    alignment: Alignment.center,
                    width: 80,
                    height: 25,
                    child: Text(
                      I18nContent.uploadFile.tr,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall!
                          .copyWith(color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 20, right: 15),
              child: Container(
                // height: 40,
                child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.all(Radius.circular(5))),
                        padding: const EdgeInsets.all(5),
                        margin: const EdgeInsets.all(2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: Get.width - 120,
                              child: Text(
                                '${profileModel?.data?.files?[index]['name']}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge!
                                    .copyWith(
                                      color: kDTCloudGray,
                                      fontSize: 14,
                                    ),
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(
                              width: 5,
                            ),

                            Link(
                                uri: Uri.parse(
                                    '${Address.storage}/${profileModel?.data?.files?[index]['path']}'),
                                target: LinkTarget.blank,
                                builder:
                                    (BuildContext ctx, FollowLink? openLink) {
                                  return GestureDetector(
                                      onTap: openLink,
                                      child: Image.asset(
                                        'images/ic_download.png',
                                        width: 15,
                                        height: 15,
                                      ));
                                }),
                            const SizedBox(
                              width: 10,
                            ),
                            GestureDetector(
                                onTap: () {
                                  // List<String>? arr = profileModel?.data?.br_file?.split(',');
                                  // arr?.removeAt(index);
                                  // requestDataWithUserSave(br_file: arr?.join(','));
                                  requestDataWithDeleteFile(index);
                                },
                                child: Image.asset(
                                  'images/ic_delete.png',
                                  width: 15,
                                  height: 15,
                                ))
                            // GestureDetector(
                            //     onTap: (){
                            //
                            //       // print('${Address.storage}/${profileModel?.data?.br_file}');
                            //       // launchUrl(Uri.parse('${Address.storage}/${profileModel?.data?.br_file}'));
                            //     },
                            //     child: Image.asset('images/ic_download.png',width: 15,height: 15,))
                          ],
                        ),
                      );
                    },
                    itemCount: profileModel?.data?.files?[0]['path'] == ''
                        ? 0
                        : profileModel?.data?.files?.length ?? 0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextEditingController productSearch = TextEditingController();
  TextEditingController postSearch = TextEditingController();

  /// product 列表

  Widget productList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.only(left: 25, right: 25),
          color: Colors.grey.shade200,
          width: Get.width,
          height: 55,
          child: _cateProductModel == null
              ? SizedBox()
              : TabBar(
                  onTap: (index) {
                    requestDataWithProductList(
                        cate_id: _cateProductModel?.data?.list?[index].cateId);
                  },
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: const BubbleTabIndicator(
                      indicatorHeight: 45.0,
                      indicatorColor: kDTCloud700,
                      tabBarIndicatorSize: TabBarIndicatorSize.tab,
                      // Other flags
                      indicatorRadius: 8,
                      insets: EdgeInsets.all(1),
                      padding: EdgeInsets.all(155)),
                  controller: cateProductTabController,
                  tabs: _cateProductModel!.data!.list!
                      .map((e) => Text('${e.cateName}'))
                      .toList(),
                  isScrollable: true,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelColor: Colors.black,
                  labelColor: Colors.white,
                ),
        ),
        Container(
          // alignment: Alignment.topCenter,
          height: 70,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 15),
            margin:
                const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(25)),
              color: AppColor.searchBgColor,
            ),
            height: 55,
            child: Row(
              children: [
                Image.asset(
                  'images/ic_search.png',
                  width: 25,
                  height: 25,
                ),
                const SizedBox(
                  width: 15,
                ),
                Expanded(
                    child: TextField(
                  controller: productSearch,
                  onSubmitted: (value) {
                    // if(productSearchController.text.isEmpty){
                    //   return;
                    // }
                    requestDataWithProductList();
                  },
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: I18nContent.productSearch.tr,
                  ),
                )),
                GestureDetector(
                  onTap: () {
                    // if(productSearchController.text.isEmpty){
                    //   return;
                    // }
                    requestDataWithProductList();
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 15),
                    width: 70,
                    height: 35,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: kDTCloud700,
                        borderRadius: BorderRadius.all(
                            Radius.circular(kRadialReactionRadius))),
                    child: Text(
                      I18nContent.search.tr,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: dataArr.isEmpty
              ? NoDataPage(
                  onTap: () {
                    requestDataWithProductList();
                  },
                )
              : ListView.builder(
                  itemBuilder: (context, index) {
                    HomeList model = dataArr[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(HomeDetailPage(
                          id: model.id!,
                        ));
                      },
                      child: Container(
                        padding: EdgeInsets.only(right: 15),
                        color: Colors.transparent,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    // width: Get.width-100,
                                    padding: EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              width: Get.width - 200,
                                              padding: const EdgeInsets.only(
                                                  left: 10, right: 10),
                                              child: Text(
                                                '${model.title}',
                                                maxLines: 1,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        Container(
                                          width: Get.width,
                                          padding: const EdgeInsets.only(
                                              left: 8, right: 5, bottom: 5),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 20,
                                                    height: 20,
                                                    decoration:
                                                        const BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  25)),
                                                    ),
                                                    clipBehavior: Clip.hardEdge,
                                                    child: CachedNetworkImage(
                                                      imageUrl:
                                                          '${Address.storage}/${model.avatar}',
                                                      progressIndicatorBuilder: (context,
                                                              url,
                                                              downloadProgress) =>
                                                          CircularProgressIndicator(
                                                              value:
                                                                  downloadProgress
                                                                      .progress),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const Icon(
                                                              Icons.error),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 5,
                                                  ),
                                                  Text(
                                                    '${model.nickName}',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall!
                                                        .copyWith(
                                                            color:
                                                                kDTCloudGray),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    18)),
                                                        color: kDTCloud700,
                                                      ),
                                                      padding: EdgeInsets.only(
                                                          left: 10,
                                                          right: 10,
                                                          top: 5,
                                                          bottom: 5),
                                                      child: model.price ==
                                                                  '0.00' ||
                                                              model.price ==
                                                                  null
                                                          ? Text(
                                                              I18nContent
                                                                  .requestQuotesFromSupplier
                                                                  .tr,
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .bodyLarge!
                                                                  .copyWith(
                                                                      color: Colors
                                                                          .white,
                                                                      fontSize:
                                                                          12),
                                                            )
                                                          : Text(
                                                              'HK\$ ${model.price}',
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .bodyLarge!
                                                                  .copyWith(
                                                                      color: Colors
                                                                          .white,
                                                                      fontSize:
                                                                          12),
                                                            ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                              // Row(
                                              //   children: [
                                              //     model.isZan==1?
                                              //     Image.asset('images/ic_zan-select.png',width: 20,height: 20,
                                              //       color: Colors.red,):
                                              //     Image.asset('images/ic_like.png',width: 20,height: 20,
                                              //       color: kDTCloudGray,),
                                              //     const SizedBox(width: 5,),
                                              //     Text('${model.zanCount}',style: Theme.of(context).
                                              //     textTheme.labelLarge!.copyWith(
                                              //         color: kDTCloudGray
                                              //     ),)
                                              //   ],
                                              // )
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                model.res == null
                                    ? const SizedBox()
                                    : CachedNetworkImage(
                                        imageUrl: '${Address.storage}'
                                            '/${model.res?.split(',')[0]}',
                                        height: 65,
                                        fit: BoxFit.cover,
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                      ),
                              ],
                            ),
                            Container(
                              color: kDTCloudGray,
                              height: 0.2,
                            )
                          ],
                        ),
                      ),
                    );
                  },
                  itemCount: dataArr.length,
                ),
        )
      ],
    );
  }

  /// post 列表
  Widget postList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.only(left: 25, right: 25),
          color: Colors.grey.shade200,
          width: Get.width,
          height: 55,
          child: _catePostModel!.data!.list! == null
              ? SizedBox()
              : TabBar(
                  onTap: (index) {
                    requestDataWithPostList(
                        cate_id: _catePostModel?.data?.list?[index].cateId);
                  },
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: const BubbleTabIndicator(
                      indicatorHeight: 45.0,
                      indicatorColor: kDTCloud700,
                      tabBarIndicatorSize: TabBarIndicatorSize.tab,
                      // Other flags
                      indicatorRadius: 8,
                      insets: EdgeInsets.all(1),
                      padding: EdgeInsets.all(155)),
                  controller: catePostTabController,
                  tabs: _catePostModel!.data!.list!
                      .map((e) => Text('${e.cateName}'))
                      .toList(),
                  isScrollable: true,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 18),
                  unselectedLabelColor: Colors.black,
                  labelColor: Colors.white,
                ),
        ),
        Container(
          // alignment: Alignment.topCenter,
          height: 70,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 15),
            margin:
                const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(25)),
              color: AppColor.searchBgColor,
            ),
            height: 55,
            child: Row(
              children: [
                Image.asset(
                  'images/ic_search.png',
                  width: 25,
                  height: 25,
                ),
                const SizedBox(
                  width: 15,
                ),
                Expanded(
                    child: TextField(
                  controller: postSearch,
                  onSubmitted: (value) {
                    // if(productSearchController.text.isEmpty){
                    //   return;
                    // }
                    requestDataWithPostList();
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: I18nContent.searchPost.tr,
                  ),
                )),
                GestureDetector(
                  onTap: () {
                    // if(productSearchController.text.isEmpty){
                    //   return;
                    // }
                    requestDataWithPostList();
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 15),
                    width: 70,
                    height: 35,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: kDTCloud700,
                        borderRadius: BorderRadius.all(
                            Radius.circular(kRadialReactionRadius))),
                    child: Text(
                      I18nContent.search.tr,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
            child: dataPostArr.isEmpty
                ? NoDataPage(
                    onTap: () {
                      requestDataWithPostList();
                    },
                  )
                : MasonryGridView.builder(
                    shrinkWrap: true,
                    // physics: NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    padding: const EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 5,
                        bottom: kBottomNavigationBarHeight),
                    itemBuilder: (context, index) {
                      HomeList model = dataPostArr[index];
                      return model.resType == 0
                          ? GestureDetector(
                              onTap: () {
                                // Get.to(YouTubePlayerPage(ids: '',));
                                Get.to(HomeDetailPage(
                                  id: model.id,
                                ));
                              },
                              child: Container(
                                // height: 100,
                                decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5))),
                                child: Container(
                                  margin: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(5))),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Text(
                                        '${model.title}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      // SizedBox(
                                      //   height: 5,
                                      // ),
                                      // Text(
                                      //   '${model.body}',
                                      //   style: Theme.of(context).textTheme.bodySmall,
                                      // ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Container(
                                        width: Get.width / 2,
                                        padding:
                                            const EdgeInsets.only(right: 5),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 20,
                                                  height: 20,
                                                  decoration:
                                                      const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                25)),
                                                  ),
                                                  clipBehavior: Clip.hardEdge,
                                                  child: CachedNetworkImage(
                                                    imageUrl:
                                                        '${Address.storage}/${model.avatar}',
                                                    progressIndicatorBuilder: (context,
                                                            url,
                                                            downloadProgress) =>
                                                        CircularProgressIndicator(
                                                            value:
                                                                downloadProgress
                                                                    .progress),
                                                    errorWidget: (context, url,
                                                            error) =>
                                                        const Icon(Icons.error),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 5,
                                                ),
                                                Text(
                                                  '${model.nickName}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall!
                                                      .copyWith(
                                                          color: kDTCloudGray),
                                                ),
                                              ],
                                            ),
                                            // Row(
                                            //   children: [
                                            //     Image.asset('images/ic_like.png',width: 20,height: 20,
                                            //       color: kDTCloudGray,),
                                            //     const SizedBox(width: 5,),
                                            //     Text(formatNumber(model.zanCount!),style: Theme.of(context).
                                            //     textTheme.labelLarge!.copyWith(
                                            //         color: kDTCloudGray
                                            //     ),)
                                            //   ],
                                            // )
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: () {
                                Get.to(HomeDetailPage(
                                  id: model.id!,
                                ));
                              },
                              child: Container(
                                clipBehavior: Clip.hardEdge,
                                decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5))),
                                // height: 330,

                                alignment: Alignment.topCenter,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    model.resType == 3
                                        ? const SizedBox()
                                        : CachedNetworkImage(
                                            imageUrl: '${Address.storage}'
                                                '/${model.res?.split(',')[0]}',
                                            // height: 220,
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                            fit: BoxFit.cover,
                                          ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.only(
                                          left: 10, right: 10),
                                      child: Text(
                                        '${model.title}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    // Container(
                                    //   padding: const EdgeInsets.only(left: 5,),
                                    //   child: Text(
                                    //     '${model.body}',
                                    //     style: Theme.of(context).textTheme.bodySmall,
                                    //   ),
                                    // ),
                                    // const SizedBox(
                                    //   height: 5,
                                    // ),
                                    Container(
                                      width: Get.width / 2,
                                      padding: const EdgeInsets.only(
                                          left: 8, right: 5, bottom: 5),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 20,
                                                height: 20,
                                                decoration: const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(25)),
                                                ),
                                                clipBehavior: Clip.hardEdge,
                                                child: CachedNetworkImage(
                                                  imageUrl:
                                                      '${Address.storage}/${model.avatar}',
                                                  progressIndicatorBuilder: (context,
                                                          url,
                                                          downloadProgress) =>
                                                      CircularProgressIndicator(
                                                          value:
                                                              downloadProgress
                                                                  .progress),
                                                  errorWidget: (context, url,
                                                          error) =>
                                                      const Icon(Icons.error),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 5,
                                              ),
                                              Text(
                                                '${model.nickName}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall!
                                                    .copyWith(
                                                        color: kDTCloudGray),
                                              ),
                                            ],
                                          ),
                                          // Row(
                                          //   children: [
                                          //     model.isZan==1?
                                          //     Image.asset('images/ic_zan-select.png',width: 20,height: 20,
                                          //       color: Colors.red,):
                                          //     Image.asset('images/ic_like.png',width: 20,height: 20,
                                          //       color: kDTCloudGray,),
                                          //     const SizedBox(width: 5,),
                                          //     Text('${model.zanCount}',style: Theme.of(context).
                                          //     textTheme.labelLarge!.copyWith(
                                          //         color: kDTCloudGray
                                          //     ),)
                                          //   ],
                                          // )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                    },
                    gridDelegate:
                        const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2),
                    itemCount: dataPostArr.length,
                  )),
      ],
    );
  }

  Widget _buildStickBox() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: FixedPersistentHeaderDelegate(onClick, height: 54),
    );
  }

  onClick(int index) {
    setState(() {
      selectIndex = index;
    });

    if (index == 0) {
      // requestDataWithInfo();
    } else if (index == 1) {
      requestDataWithPostList();
    } else {
      requestDataWithProductList();
    }
  }
}

typedef CallbackFunction = void Function(int);

class FixedPersistentHeaderDelegate extends SliverPersistentHeaderDelegate {
  final CallbackFunction callback;

  final double height;
  FixedPersistentHeaderDelegate(this.callback, {required this.height});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
        height: height,
        alignment: Alignment.center,
        color: Colors.white,
        child: buildTabBar());
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant FixedPersistentHeaderDelegate oldDelegate) {
    return oldDelegate.height != height;
  }

  Widget buildTabBar() {
    return Container(
      margin: EdgeInsets.only(left: 5),
      child: TabBar(
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(),
        onTap: (index) {
          callback(index);
        },
        // indicator: const BubbleTabIndicator(
        //     indicatorHeight: 45.0,
        //     indicatorColor: Colors.yellow,
        //     tabBarIndicatorSize: TabBarIndicatorSize.tab,
        //     // Other flags
        //     indicatorRadius: 8,
        //     insets: EdgeInsets.all(1),
        //     padding: EdgeInsets.all(155)
        // ),
        isScrollable: false,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelColor: Colors.grey,
        labelColor: AppColor.themeColor,
        tabs: _tabs.map((String name) => Tab(text: name.tr)).toList(),
        controller: tabController,
      ),
    );
  }
}
