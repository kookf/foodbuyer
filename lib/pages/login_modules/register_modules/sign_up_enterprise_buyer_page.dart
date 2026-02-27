import 'dart:io';
import 'package:bot_toast/bot_toast.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/pages/login_modules/register_modules/register_complete_page.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/utils.dart';
import '../../../common/colors.dart';
import '../../../common/style.dart';
import '../../../components/my_webview.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/hexcolor.dart';
import '../../../utils/persisten_storage.dart';
import '../verified_email_modules/verification_code_page.dart';
import 'package:dio/dio.dart';
import 'package:get/route_manager.dart';

class SignUpEnterPriseBuyerPage extends StatefulWidget {
  List cateArr;
  List interestedCateArr;

  SignUpEnterPriseBuyerPage(this.cateArr, this.interestedCateArr, {Key? key})
      : super(key: key);

  @override
  State<SignUpEnterPriseBuyerPage> createState() =>
      _SignUpEnterPriseBuyerPageState();
}

class _SignUpEnterPriseBuyerPageState extends State<SignUpEnterPriseBuyerPage> {
  var selectValue;
  bool termsAndAgreement = true;

  List listFilePaths = [];

  String logFilePath = '';

  /// 上传图片
  selectImages() async {
    print(listFilePaths.length);

    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result != null && result.files.single.path != null) {
          logFilePath = result.files.single.path!;
          setState(() {});
        }
      } on Exception catch (e) {
        print('Error picking images: $e');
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
          logFilePath = file.path;
          setState(() {});
        }
      }
    } on Exception catch (e) {
      print('Error picking images: $e');
    }
  }

  /// 注册一个公司账号

  TextEditingController userNameController = TextEditingController();
  TextEditingController businessController = TextEditingController();
  TextEditingController companyNameController = TextEditingController();
  TextEditingController companyNameEnController = TextEditingController();
  TextEditingController contactNameController = TextEditingController();
  TextEditingController contactNumberController = TextEditingController();
  TextEditingController contactEmailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmedPasswordController = TextEditingController();

  requestDataWithCreateIndividual() async {
    var params = {
      'nick_name': userNameController.text,
      'company_name': companyNameController.text,
      'company_name_en': companyNameEnController.text,
      'contact_name': contactNameController.text,
      'contact_number': contactNumberController.text,
      'contact_email': contactEmailController.text,
      'business': businessController.text,
      'password': passwordController.text,
      'confirmed_password': confirmedPasswordController.text,
      'logo': logFilePath,
      'br_file': logFilePath,
      'city_pid': await PersistentStorage().getStorage('cityPid'),
      'city_cid': await PersistentStorage().getStorage('cityCid'),
      'city_id': await PersistentStorage().getStorage('cityQid'),
      'location_id': await PersistentStorage().getStorage('region'),
      'company_cates': widget.cateArr.join(','),
      'cate_ids': widget.interestedCateArr.join(','),
    };
    var json = await DioManager()
        .kkRequest(Address.userCreateCompany, bodyParams: params);
    if (json['code'] == 200) {
      BotToast.showText(text: I18nContent.registerSuccessful);
      Get.back();
      Get.to(RegisterCompletePage(contactEmailController.text));
      await PersistentStorage().setStorage('password', passwordController.text);
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getRegion();
  }

  getRegion() async {
    int type = await PersistentStorage().getStorage('region');
    if (type == 1) {
      selectValue = '+852';
    } else if (type == 2) {
      selectValue = '+853';
    } else {
      selectValue = '+86';
    }
    setState(() {});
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

  @override
  Widget build(BuildContext context) {
    ThemeData baseColor = Theme.of(context);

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
                          text: I18nContent.signupLabel.tr,
                          style: baseColor.textTheme.headlineSmall!
                              .copyWith(color: Colors.black),
                          children: [
                            TextSpan(
                                text: ' ${I18nContent.enterPriseBuyerLabel.tr}',
                                style: baseColor.textTheme.headlineSmall!
                                    .copyWith(color: kDTCloud700))
                          ]),
                    ),
                  ),
                  // Container(
                  //   padding: EdgeInsets.only(left: 35, right: 55, top: 15),
                  //   child: Center(
                  //     child: Text(
                  //         I18nContent.pleaseYouRegisteredEmailAndPassword.tr,
                  //         style: baseColor.textTheme.titleLarge!
                  //             .copyWith(color: kDTCloudGray)),
                  //   ),
                  // ),
                  Container(
                    margin: EdgeInsets.only(left: 35, top: 25),
                    child: Text(
                      I18nContent.userNameDisPlayInChatroom.tr,
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      controller: companyNameEnController,
                      decoration: InputDecoration(border: InputBorder.none),
                    ),
                  ),

                  Container(
                    margin: EdgeInsets.only(left: 35, top: 25),
                    child: Text(
                      I18nContent.businessRegistrationNumber.tr,
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      controller: businessController,
                      decoration: InputDecoration(border: InputBorder.none),
                    ),
                  ),

                  Container(
                    margin: EdgeInsets.only(left: 35, top: 25),
                    child: Text(
                      I18nContent.uploadBusinessRegistration.tr,
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                                  color: Colors.transparent,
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
                      // constraints: BoxConstraints(
                      //   minHeight: 100
                      // ),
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
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        Text(
                                          I18nContent
                                              .addBusinessRegistration.tr,
                                          style: size17SmailW700,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  )),
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  // Container(
                  //   margin: EdgeInsets.only(left: 35, top: 25),
                  //   child: Text(
                  //     I18nContent.companyLogo.tr,
                  //     style: baseColor.textTheme.headlineSmall!
                  //         .copyWith(color: Colors.black),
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
                  //     style: baseColor.textTheme.headlineSmall!
                  //         .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      I18nContent.primaryContactEmail.tr,
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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
                      style: baseColor.textTheme.headlineSmall!
                          .copyWith(color: Colors.black),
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

                  GestureDetector(
                    onTap: () {
                      Get.to(MyWebView('',
                          'https://www.termsfeed.com/live/ced10d92-64d8-4bf1-945a-4a92c3119da2'));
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
                    height: 15,
                  )

                  // Container(
                  //   margin: EdgeInsets.only(left: 35, top: 25),
                  //   child: Text(
                  //     I18nContent.advertisementOptional.tr,
                  //     style: size18BlackW700,
                  //   ),
                  // ),
                  // Container(
                  //   color: Colors.white,
                  //   padding: EdgeInsets.only(left: 35,right: 0,top: 5),
                  //   child: Row(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       // Radio(value: 0, groupValue: 0, onChanged: (onChanged){
                  //       //
                  //       // }),
                  //       Padding(padding: EdgeInsets.only(top: 3),child: Image.asset('images/ic_radio.png',width: 20,height: 20,),),
                  //       SizedBox(width: 15,),
                  //       Container(
                  //         height: 55,
                  //         width: Get.width - 100,
                  //         child:Text('Lorem ipsum dolor sit amet consectetur. '
                  //             'Tristique urna feugiat feugiat diam nascetur vestibulum eget bibendum. ',style: TextStyle(
                  //           fontSize: 14,color: AppColor.smallTextColor,
                  //         ),maxLines: 3,),
                  //       )
                  //
                  //     ],
                  //   ),
                  // ),
                  //
                  // Container(
                  //   margin: EdgeInsets.only(left: 35, top: 25),
                  //   child: Text(
                  //     'Terms and agreement  ',
                  //     style: size18BlackW700,
                  //   ),
                  // ),
                  // Container(
                  //   color: Colors.white,
                  //   padding: EdgeInsets.only(left: 35,right: 0,top: 5),
                  //   child: Row(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       // Radio(value: 0, groupValue: 0, onChanged: (onChanged){
                  //       //
                  //       // }),
                  //       Padding(padding: EdgeInsets.only(top: 3),child: Image.asset('images/ic_radio.png',width: 20,height: 20,),),
                  //       SizedBox(width: 15,),
                  //       Container(
                  //         height: 55,
                  //         width: Get.width -100,
                  //         child:Text('Lorem ipsum dolor sit amet consectetur. '
                  //             'Tristique urna feugiat feugiat diam nascetur vestibulum eget bibendum. ',style: TextStyle(
                  //           fontSize: 14,color: AppColor.smallTextColor,
                  //         ),maxLines: 3,),
                  //       )
                  //
                  //     ],
                  //   ),
                  // )
                ],
              ),
            ),
            Container(
              height: 55,
              child: Center(
                child: MaterialButton(
                  onPressed: () {
                    // Get.to(VerificationCodePage());

                    requestDataWithCreateIndividual();
                  },
                  color: AppColor.themeColor,
                  minWidth: Get.width - 80,
                  height: 45,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(22))),
                  child: Text(
                    I18nContent.signupLabel.tr,
                    style: TextStyle(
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
