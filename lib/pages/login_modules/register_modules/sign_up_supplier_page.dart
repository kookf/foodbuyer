import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/components/my_webview.dart';
import 'package:food_buyer/pages/login_modules/register_modules/register_complete_page.dart';
import 'package:food_buyer/pages/login_modules/register_modules/user_agreement_page.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'dart:io';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../common/colors.dart';
import '../../../common/foodbuyer_colors.dart';
import '../../../common/style.dart';
import '../../../lang/message.dart';
import '../../../utils/hexcolor.dart';
import '../verified_email_modules/verification_code_page.dart';
import 'package:dio/dio.dart';
import 'package:get/route_manager.dart';
import 'package:get/utils.dart';

import '../verified_email_modules/verified_email_page.dart';

// Simple Media class to replace image_pickers Media
class Media {
  String? path;
}

class SignUpSupplierPage extends StatefulWidget {
  List cateArr;
  List interestedCateArr;

  SignUpSupplierPage(this.cateArr, this.interestedCateArr, {Key? key})
      : super(key: key);

  @override
  State<SignUpSupplierPage> createState() => _SignUpSupplierPageState();
}

class _SignUpSupplierPageState extends State<SignUpSupplierPage> {
  var selectValue;

  bool overseas = true;
  bool acceptanceEnterPrise = true;
  bool acceptanceIndividual = true;
  int advertisement = 0;
  bool termsAndAgreement = true;
  String logFilePath = '';
  TextEditingController userNameController = TextEditingController();
  TextEditingController businessController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  TextEditingController companyNameEnController = TextEditingController();
  TextEditingController contactNameController = TextEditingController();
  TextEditingController contactNumberController = TextEditingController();
  TextEditingController contactEmailController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController introduceController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmedPasswordController = TextEditingController();

  requestDataWithCreateSupplier() async {
    var params = {
      'nick_name': userNameController.text,
      'company_name': companyNameController.text,
      'company_name_en': companyNameEnController.text,
      'contact_name': contactNameController.text,
      'contact_number': contactNumberController.text,
      'contact_email': contactEmailController.text,
      'location': locationController.text,
      'introduce': locationController.text,
      'password': passwordController.text,
      'confirmed_password': confirmedPasswordController.text,
      'logo': logFilePath,
      'br_file': logFilePath,
      'advertisment': advertisement,
      'accept_overseas': overseas == true ? 1 : 0,
      'accept_enterprise': acceptanceEnterPrise == true ? 1 : 0,
      'accept_individual': acceptanceIndividual == true ? 1 : 0,
      'cate_ids': widget.interestedCateArr.join(','),

      /// 爱好
      'supplier_cates': widget.cateArr.join(','),

      /// 供应商分类
      'city_pid': await PersistentStorage().getStorage('cityPid'),
      'city_cid': await PersistentStorage().getStorage('cityCid'),
      'city_id': await PersistentStorage().getStorage('cityQid'),
      'location_id': await PersistentStorage().getStorage('region'),
    };
    var json = await DioManager()
        .kkRequest(Address.userCreateSupplier, bodyParams: params);
    if (json['code'] == 200) {
      Get.back();
      Get.to(VerifiedEmailPage(contactEmailController.text));
      BotToast.showText(text: '注冊成功');
      await PersistentStorage().setStorage('password', passwordController.text);

      // Get.to(RegisterCompletePage());
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  Future requestDataWithFilePath(var value) async {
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
        await DioManager().kkRequest(Address.pUpload, bodyParams: formData);
    return json;
  }

  /// 上传一張图片
  List<Media> imageArr = [];
  selectImages() async {
    // Android：走系统文件选择器
    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.path != null) {
          requestDataWithFilePath([result.files.single.path]).then((json1) {
            String path = json1['data']['path'];
            logFilePath = path;
            setState(() {});
          });
        }
      } on Exception catch (e) {
        BotToast.showText(text: 'error: $e');
      }
      return;
    }

    // iOS：保留 wechat_assets_picker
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
          requestDataWithFilePath([file.path]).then((json1) {
            String path = json1['data']['path'];
            logFilePath = path;
            setState(() {});
          });
        }
      }
    } on Exception catch (e) {
      BotToast.showText(text: 'error: $e');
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    getRegion();
  }

  getRegion() async {
    int type = await PersistentStorage().getStorage('region');

    var cityPid = await PersistentStorage().getStorage('cityPid');
    var cityId = await PersistentStorage().getStorage('cityId');
    var cityQid = await PersistentStorage().getStorage('cityQid');
    print('cityPid == ${cityPid}');
    print('cityId === ${cityId}');
    print('type === ${type}');
    print('cateArr === ${widget.cateArr}');
    print('interestedCate === ${widget.interestedCateArr}');
    if (type == 1) {
      selectValue = '+852';
      locationController.text = '香港';
    } else if (type == 2) {
      selectValue = '+853';
      locationController.text = '澳門';
    } else {
      selectValue = '+86';
      locationController.text = '大陸';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 35, top: 15),
                      child: RichText(
                        text: TextSpan(
                            text: '${I18nContent.signupLabel.tr} ',
                            style: Theme.of(context).textTheme.headlineSmall,
                            children: [
                              TextSpan(
                                  text: I18nContent.supplier.tr,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall!
                                      .copyWith(color: kDTCloud700))
                            ]),
                      ),
                    ),
                    // Container(
                    //   padding: EdgeInsets.only(left: 35, right: 55, top: 15),
                    //   child: Center(
                    //       child: Text(
                    //        I18nContent.pleaseYouRegisteredEmailAndPassword.tr,
                    //         style: TextStyle(
                    //             color: AppColor.smallTextColor,
                    //             fontWeight: FontWeight.w500,
                    //             fontSize: 18),
                    //       )),
                    // ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.userNameDisPlayInChatroom.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: userNameController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.companyNameLocal.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: companyNameController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.companyNameEn.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(5))),
                      margin: const EdgeInsets.only(left: 30, right: 35),
                      padding: const EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: companyNameEnController,
                        decoration:
                            const InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    // GestureDetector(
                    //   onTap: (){
                    //     Get.bottomSheet(Container(height: 200,
                    //       color: Colors.white,
                    //       child: CupertinoPicker(
                    //
                    //           itemExtent: 28,
                    //           onSelectedItemChanged: (position) {
                    //             print('The position is $position');
                    //           },
                    //           children: [
                    //             Text('data'),
                    //             Text('data'),
                    //           ]),
                    //     ),
                    //     );
                    //   },
                    //   child: Container(
                    //     margin: EdgeInsets.only(left: 35, top: 25),
                    //     child: Text(
                    //       '選擇城市',
                    //       style: Theme.of(context).textTheme.headlineSmall,
                    //     ),
                    //   ),
                    // ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.businessRegistrationNumber.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(5))),
                      margin: const EdgeInsets.only(left: 30, right: 35),
                      padding: const EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: businessController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.uploadBusinessRegistration.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    GestureDetector(
                      onTap: () async {
                        Get.bottomSheet(
                          Container(
                            height: 150,
                            width: Get.width,
                            color: Colors.white,
                            child: Column(
                              children: [
                                Expanded(
                                    child: GestureDetector(
                                  onTap: () {
                                    selectImages();
                                    Get.back();
                                  },
                                  child: Container(
                                    color: Colors.transparent,
                                    alignment: Alignment.center,
                                    child: Text(I18nContent.takePictures.tr),
                                  ),
                                )),
                                Expanded(
                                    child: GestureDetector(
                                  onTap: () async {
                                    Get.back();
                                    FilePickerResult? result = await FilePicker
                                        .platform
                                        .pickFiles(allowMultiple: false);
                                    requestDataWithFilePath(result!.files)
                                        .then((json1) {
                                      String path = json1['data']['path'];
                                      logFilePath = path;
                                      setState(() {});
                                    });
                                  },
                                  child: Container(
                                    color: Colors.white,
                                    alignment: Alignment.center,
                                    child: Text(I18nContent.selectFromAlbum.tr),
                                  ),
                                )),
                              ],
                            ),
                          ),
                        );

                        // FilePickerResult? result = await FilePicker.platform.pickFiles(
                        //     allowMultiple: false
                        // );
                        // requestDataWithFilePath(result!.files).then((json1) {
                        //   String path = json1['data']['path'];
                        //   logFilePath = path;
                        //   setState(() {
                        //
                        //   });
                        // });
                      },
                      child: Container(
                        // height: 150,
                        margin: EdgeInsets.only(left: 35, right: 35),
                        child: logFilePath != ''
                            ? Text('已上传文件')
                            : DottedBorder(
                                color: Colors.grey,
                                borderType: BorderType.RRect,
                                radius: Radius.circular(10),
                                strokeWidth: 0.5,
                                child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(12)),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Image.asset('images/ic_add.png'),
                                          SizedBox(
                                            height: 15,
                                          ),
                                          Text(
                                            I18nContent
                                                .addBusinessRegistration.tr,
                                            style: size17SmailW700,
                                            textAlign: TextAlign.center,
                                          )
                                        ],
                                      ),
                                    )),
                              ),
                      ),
                    ),

                    // Container(
                    //   margin: EdgeInsets.only(left: 35, top: 25),
                    //   child: Text(
                    //     I18nContent.companyLogo.tr,
                    //     style: Theme.of(context).textTheme.headlineSmall,
                    //   ),
                    // ),
                    // SizedBox(
                    //   height: 15,
                    // ),
                    // Container(
                    //   height: 120,
                    //   margin: EdgeInsets.only(left: 35, right: 35),
                    //   child: DottedBorder(
                    //     color: Colors.grey,
                    //     borderType: BorderType.RRect,
                    //     radius: Radius.circular(10),
                    //     strokeWidth: 0.5,
                    //     child: ClipRRect(
                    //         borderRadius: BorderRadius.all(Radius.circular(12)),
                    //         child: Center(
                    //           child: Column(
                    //             mainAxisAlignment: MainAxisAlignment.center,
                    //             children: [
                    //               Image.asset('images/ic_add.png'),
                    //               SizedBox(
                    //                 height: 15,
                    //               ),
                    //               Text(
                    //                 'Add image of company logo',
                    //                 style: size17SmailW700,
                    //               )
                    //             ],
                    //           ),
                    //         )),
                    //   ),
                    // ),

                    // Container(
                    //   margin: EdgeInsets.only(left: 35, top: 25),
                    //   child: Text(
                    //     I18nContent.companyDescriptionOptional.tr,
                    //     style: Theme.of(context).textTheme.headlineSmall,
                    //   ),
                    // ),
                    // SizedBox(
                    //   height: 15,
                    // ),
                    // Container(
                    //   margin: EdgeInsets.only(left: 35, right: 35),
                    //   padding: EdgeInsets.only(left: 15),
                    //   decoration: BoxDecoration(
                    //     border: Border.all(
                    //         width: 0.5, color: AppColor.smallTextColor),
                    //     borderRadius: BorderRadius.all(Radius.circular(8)),
                    //   ),
                    //   child: TextField(
                    //     decoration: InputDecoration(
                    //         hintText: 'Type in your description',
                    //         border: InputBorder.none),
                    //     maxLines: 5,
                    //   ),
                    //   height: 200,
                    // ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.primaryContactName.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: contactNameController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.contactNumber.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 25),
                          color: Colors.white,
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                color: HexColor('#F5F5F5'),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(5))),
                            margin: EdgeInsets.only(left: 0, right: 35),
                            padding: EdgeInsets.only(left: 15),
                            child: TextField(
                              controller: contactNumberController,
                              decoration:
                                  InputDecoration(border: InputBorder.none),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.location.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: locationController,
                        decoration: InputDecoration(
                            hintText: 'Type in your Location',
                            border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.primaryContactEmail.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        controller: contactEmailController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.primaryContactPassword.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        obscureText: true,
                        controller: passwordController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.confirmedPassword.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: HexColor('#F5F5F5'),
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        obscureText: true,
                        controller: confirmedPasswordController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 5),
                      child: Text(
                        I18nContent.overseasService.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 35, right: 0, top: 5),
                      child: Row(
                        children: [
                          GestureDetector(
                              onTap: () {
                                if (overseas == false) {
                                  overseas = true;
                                }
                                setState(() {});
                              },
                              child: overseas == true
                                  ? Image.asset(
                                      'images/ic_check.png',
                                      width: 20,
                                      height: 20,
                                      color: kDTCloud700,
                                    )
                                  : Image.asset(
                                      'images/ic_radio.png',
                                      width: 20,
                                      height: 20,
                                    )),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'YES',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                          SizedBox(
                            width: 55,
                          ),
                          GestureDetector(
                            onTap: () {
                              if (overseas == true) {
                                overseas = false;
                              }
                              setState(() {});
                            },
                            child: overseas == false
                                ? Image.asset(
                                    'images/ic_check.png',
                                    width: 20,
                                    height: 20,
                                    color: kDTCloud700,
                                  )
                                : Image.asset(
                                    'images/ic_radio.png',
                                    width: 20,
                                    height: 20,
                                  ),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'NO',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.acceptanceOfEnterpriseBuyer.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 35, right: 0, top: 5),
                      child: Row(
                        children: [
                          GestureDetector(
                              onTap: () {
                                if (acceptanceEnterPrise == false) {
                                  acceptanceEnterPrise = true;
                                }
                                setState(() {});
                              },
                              child: acceptanceEnterPrise == true
                                  ? Image.asset(
                                      'images/ic_check.png',
                                      width: 20,
                                      height: 20,
                                      color: kDTCloud700,
                                    )
                                  : Image.asset(
                                      'images/ic_radio.png',
                                      width: 20,
                                      height: 20,
                                    )),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'YES',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                          SizedBox(
                            width: 55,
                          ),
                          GestureDetector(
                            onTap: () {
                              if (acceptanceEnterPrise == true) {
                                acceptanceEnterPrise = false;
                              }
                              setState(() {});
                            },
                            child: acceptanceEnterPrise == false
                                ? Image.asset(
                                    'images/ic_check.png',
                                    width: 20,
                                    height: 20,
                                    color: kDTCloud700,
                                  )
                                : Image.asset(
                                    'images/ic_radio.png',
                                    width: 20,
                                    height: 20,
                                  ),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'NO',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.only(left: 35, top: 25),
                      child: Text(
                        I18nContent.acceptanceOfIndividualBuyer.tr,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 35, right: 0, top: 5),
                      child: Row(
                        children: [
                          GestureDetector(
                              onTap: () {
                                if (acceptanceIndividual == false) {
                                  acceptanceIndividual = true;
                                }
                                setState(() {});
                              },
                              child: acceptanceIndividual == true
                                  ? Image.asset(
                                      'images/ic_check.png',
                                      width: 20,
                                      height: 20,
                                      color: kDTCloud700,
                                    )
                                  : Image.asset(
                                      'images/ic_radio.png',
                                      width: 20,
                                      height: 20,
                                    )),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'YES',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                          SizedBox(
                            width: 55,
                          ),
                          GestureDetector(
                            onTap: () {
                              if (acceptanceIndividual == true) {
                                acceptanceIndividual = false;
                              }
                              setState(() {});
                            },
                            child: acceptanceIndividual == false
                                ? Image.asset(
                                    'images/ic_check.png',
                                    width: 20,
                                    height: 20,
                                    color: kDTCloud700,
                                  )
                                : Image.asset(
                                    'images/ic_radio.png',
                                    width: 20,
                                    height: 20,
                                  ),
                          ),
                          SizedBox(
                            width: 15,
                          ),
                          Text(
                            'NO',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(color: kDTCloudGray, fontSize: 14),
                          ),
                        ],
                      ),
                    ),

                    // GestureDetector(
                    //   onTap: (){
                    //     if(advertisement == 1){
                    //       advertisement = 0;
                    //     }else{
                    //       advertisement = 1;
                    //     }
                    //     setState(() {
                    //
                    //     });
                    //   },
                    //   child: Container(
                    //     margin: EdgeInsets.only(left: 35, top: 25),
                    //     child: Row(
                    //       children: [
                    //         Padding(padding: EdgeInsets.only(top: 3),
                    //           child:advertisement==1?Image.asset('images/ic_check.png',
                    //             width: 20,height: 20,color: kDTCloud700,
                    //           ):
                    //           Image.asset('images/ic_radio.png',width: 20, height: 20,),),
                    //         SizedBox(width: 15,),
                    //         Text(
                    //           I18nContent.advertisementOptional.tr,
                    //           style: Theme.of(context).textTheme.headlineSmall,
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),

                    GestureDetector(
                      onTap: () {
                        Get.to(UserAgreementPage());
                        // Get.to(MyWebView('','https://www.termsfeed.com/live/ced10d92-64d8-4bf1-945a-4a92c3119da2'));
                      },
                      child: Container(
                        margin: EdgeInsets.only(left: 35, top: 25),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: termsAndAgreement == true
                                  ? Image.asset(
                                      'images/ic_check.png',
                                      width: 20,
                                      height: 20,
                                      color: kDTCloud700,
                                    )
                                  : Image.asset(
                                      'images/ic_radio.png',
                                      width: 20,
                                      height: 20,
                                    ),
                            ),
                            SizedBox(
                              width: 15,
                            ),
                            Text(
                              I18nContent.termsAndAgreement.tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall!
                                  .copyWith(color: kDTCloud700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 50,
                    )
                  ],
                ),
              ),
              Container(
                height: 55,
                child: Center(
                  child: MaterialButton(
                    onPressed: () {
                      if (passwordController.text.isEmpty ||
                          confirmedPasswordController.text.isEmpty) {
                        return;
                      }
                      requestDataWithCreateSupplier();
                      // Get.to(VerificationCodePage());
                    },
                    color: AppColor.themeColor,
                    minWidth: Get.width - 80,
                    height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(22))),
                    child: Text(
                      I18nContent.signupLabel.tr,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
