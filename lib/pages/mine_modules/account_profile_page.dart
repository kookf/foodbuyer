import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/event_utils.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:get/utils.dart';
import 'dart:io';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../common/colors.dart';
import 'package:dio/dio.dart';
import 'package:get/route_manager.dart';
import 'package:file_picker/file_picker.dart';

import '../../utils/persisten_storage.dart';

class AccountProfilePage extends StatefulWidget {
  const AccountProfilePage({Key? key}) : super(key: key);
  @override
  State<AccountProfilePage> createState() => _AccountProfilePageState();
}

class _AccountProfilePageState extends State<AccountProfilePage> {
  TextEditingController companyController = TextEditingController();
  TextEditingController nicknameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController supplierNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();

  TextEditingController remarkController = TextEditingController();

  //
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

  /// 上传图片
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

  /// 获取个人信息
  ProfileModel? profileModel;
  requestDataWithProfile() async {
    var params = {
      'user_id': await PersistentStorage().getStorage('id'),
    };

    var json =
        await DioManager().kkRequest(Address.userInfo, bodyParams: params);
    ProfileModel model = ProfileModel.fromJson(json);
    profileModel = model;
    companyController.text = '${profileModel?.data?.name ?? '暫無'}';
    nicknameController.text = '${profileModel?.data?.nickName}';
    emailController.text = '${profileModel?.data?.email}';

    setState(() {});
  }

  /// 修改信息
  requestDataWithUserSave(var nickName) async {
    var params = {
      'nick_name': nickName,
      'introduce': remarkController.text,
    };
    var json =
        await DioManager().kkRequest(Address.userSave, bodyParams: params);

    if (json['code'] == 200) {
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    } else {
      BotToast.showText(text: json['message']);
    }
    EventBusUtil.fire('menuRefresh');
    requestDataWithProfile();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithProfile();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData baseColor = Theme.of(context);

    return Scaffold(
        appBar: AppBar(
          actions: [
            // TextButton(onPressed: (){
            //
            // }, child: Text(I18nContent.done.tr))
          ],
          title: Text(I18nContent.accountProfile.tr),
        ),
        body: Container(
          color: AppColor.bgColor,
          child: ListView(
            padding: const EdgeInsets.only(top: 20),
            children: [
              GestureDetector(
                onTap: () {
                  selectImages();
                },
                child: Container(
                  alignment: Alignment(0, 0.2),
                  child: Container(
                    height: 120,
                    width: 120,
                    decoration: const BoxDecoration(
                      color: kDTCloud50,
                      borderRadius: BorderRadius.all(Radius.circular(60)),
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
              ),
              const SizedBox(
                height: 5,
              ),
              Container(
                width: Get.width,
                alignment: Alignment.center,
                color: Colors.transparent,
                height: 45,
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    profileModel?.data?.type == 2
                        ? '${profileModel?.data?.company['company_name']}'
                        : '${profileModel?.data?.nickName}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(color: kDTCloudGray),
                  ),
                ),
                // Text('${profileModel?.data?.supplier_name}',
                //   style: Theme.of(context).textTheme.headlineSmall,),
              ),
              Container(
                alignment: Alignment.center,
                child: Text(
                  '${profileModel?.data?.supplier_location ?? ''}',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall!
                      .copyWith(color: kDTCloudGray),
                ),
              ),

              // Padding(
              //   padding: const EdgeInsets.only(left: 25),
              //   child: Row(
              //     children: [
              //       Text(I18nContent.about.tr,style: Theme.of(context).textTheme.headlineSmall,),
              //     ],
              //   ),
              // ),
              // Container(
              //   padding: EdgeInsets.only(left: 15),
              //   margin: EdgeInsets.only(left: 15,right: 15,top: 5),
              //   decoration: BoxDecoration(
              //     border: Border.all(width: 0.5,color: kDTCloudGray),
              //     borderRadius: BorderRadius.all(Radius.circular(5)),
              //   ),
              //   // height: 115,
              //   child: TextField(enabled: false,
              //     controller:remarkController..text = '${profileModel?.data?.remark??'暫無'}',
              //     maxLines: 4,
              //     textInputAction: TextInputAction.done,
              //     onSubmitted: (value){
              //       requestDataWithUserSave(profileModel?.data?.nickName);
              //     },
              //     decoration: InputDecoration(
              //         hintText: '请输入',
              //         border: InputBorder.none
              //     ),
              //   ),
              // ),

              SizedBox(
                height: 25,
              ),

              Padding(
                padding: const EdgeInsets.only(left: 25),
                child: Row(
                  children: [
                    Text(
                      I18nContent.nickName.tr,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 15, right: 15),
                padding: EdgeInsets.only(left: 25),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(
                      color: kDTCloud500,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                height: 40,
                child: TextField(
                  controller: nicknameController
                    ..text = '${profileModel?.data?.nickName}',
                  inputFormatters: [LengthLimitingTextInputFormatter(20)],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintStyle: TextStyle(fontSize: 14),
                    hintText: 'name',
                  ),
                  onSubmitted: (value) {
                    requestDataWithUserSave(value);
                  },
                  style: TextStyle(fontSize: 14),
                ),
              ),

              SizedBox(
                height: 25,
              ),

              Padding(
                padding: const EdgeInsets.only(left: 25),
                child: Row(
                  children: [
                    Text(
                      I18nContent.emailAddressLabel.tr,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 15, right: 15),
                padding: EdgeInsets.only(left: 25),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(
                      color: kDTCloud500,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                height: 40,
                child: TextField(
                  enabled: false,
                  controller: emailController,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintStyle: TextStyle(fontSize: 14),
                    hintText: I18nContent.emailAddressLabel.tr,
                  ),
                  style: TextStyle(fontSize: 14),
                ),
              ),

              SizedBox(
                height: 25,
              ),

              Padding(
                padding: const EdgeInsets.only(left: 25),
                child: Row(
                  children: [
                    Text(
                      I18nContent.phoneLabel.tr,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 15, right: 15),
                padding: EdgeInsets.only(left: 25),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    border: Border.all(
                      color: kDTCloud500,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                height: 40,
                child: TextField(
                  enabled: false,
                  controller: phoneController
                    ..text = '${profileModel?.data?.phone}',
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintStyle: TextStyle(fontSize: 14),
                    hintText: I18nContent.phoneLabel.tr,
                  ),
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ));
  }
}

class ProfileModel {
  int? code;
  String? message;
  Data? data;

  ProfileModel({this.code, this.message, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? name;
  String? avatar;
  String? email;
  String? phone;
  var phone_pfx;
  String? br_file;
  var accob;
  var accept_overseas;
  var accept_individual;
  var accept_enterprise;
  var supplier_location;
  List? files;
  String? nickName;
  int? type;
  var supplier_name;
  var bg;
  var supplier_cate_ids;
  var remark;
  var introduce;
  var supplier_id;
  var company;
  var supplier;
  var contact_number;

  Data(
      {this.id,
      this.name,
      this.avatar,
      this.email,
      this.phone,
      this.phone_pfx,
      this.br_file,
      this.accob,
      this.accept_overseas,
      this.accept_enterprise,
      this.accept_individual,
      this.nickName,
      this.supplier_name,
      this.supplier_cate_ids,
      this.supplier_location,
      this.files,
      this.bg,
      this.company,
      this.remark,
      this.introduce,
      this.supplier_id,
      this.supplier,
      this.contact_number,
      this.type});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    avatar = json['avatar'];
    email = json['email'];
    company = json['company'];
    accept_overseas = json['accept_overseas'];
    accept_enterprise = json['accept_enterprise'];
    accept_individual = json['accept_individual'];
    phone = json['phone'];
    phone_pfx = json['phone_pfx'];
    br_file = json['br_file'];
    accob = json['accob'];
    files = json['files'];
    supplier_location = json['supplier_location'];
    bg = json['bg'];
    nickName = json['nick_name'];
    supplier_name = json['supplier_name'];
    supplier = json['supplier'];
    supplier_cate_ids = json['supplier_cate_ids'];
    type = json['type'];
    remark = json['remark'];
    supplier_id = json['supplier_id'];
    introduce = json['introduce'];
    contact_number = json['contact_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['avatar'] = this.avatar;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['nick_name'] = this.nickName;
    data['type'] = this.type;
    return data;
  }
}
