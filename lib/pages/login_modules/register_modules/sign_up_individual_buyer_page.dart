import 'package:bot_toast/bot_toast.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/register_modules/register_complete_page.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../common/style.dart';
import '../../../components/my_webview.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../verified_email_modules/verification_code_page.dart';
import '../verified_email_modules/verified_email_page.dart';
import 'countdown_button.dart';

class SignUpIndividualBuyerPage extends StatefulWidget {
  List cateArr;
  SignUpIndividualBuyerPage(this.cateArr, {Key? key}) : super(key: key);

  @override
  State<SignUpIndividualBuyerPage> createState() =>
      _SignUpIndividualBuyerPageState();
}

class _SignUpIndividualBuyerPageState extends State<SignUpIndividualBuyerPage> {
  bool verify = false;
  var selectValue;
  bool termsAndAgreement = true;

  TextEditingController userNameTextEditingController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController nickNameTextEditingController = TextEditingController();
  TextEditingController phoneTextEditingController = TextEditingController();
  TextEditingController emailTextEditingController = TextEditingController();
  // TextEditingController locationTextEditingController = TextEditingController();
  TextEditingController passwordTextEditingController = TextEditingController();
  TextEditingController confirmedPasswordTextEditingController =
      TextEditingController();

  List listFilePaths = [];

  /// 上传图片
  selectImages() async {
    print(listFilePaths.length);

    if (Platform.isAndroid) {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: true,
        );
        listFilePaths.clear();
        if (result != null) {
          for (final f in result.files) {
            if (f.path != null) {
              listFilePaths.add(f.path);
            }
          }
        }
        print(listFilePaths.length);
        setState(() {});
      } on Exception catch (e) {
        print('Error: $e');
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

      listFilePaths.clear();
      if (resultList != null) {
        for (AssetEntity asset in resultList) {
          File? file = await asset.file;
          if (file != null) {
            listFilePaths.add(file.path);
          }
        }
      }
      print(listFilePaths.length);
      setState(() {});
    } on Exception catch (e) {
      print('Error: $e');
    }
  }

  /// 注册個人账号

  requestDataWithRegister() async {
    var params = {
      'name': userNameTextEditingController.text,
      'nick_name': nickNameTextEditingController.text,
      'phone': phoneTextEditingController.text,
      'email': emailTextEditingController.text,
      // 'location': locationTextEditingController.text,
      'password': passwordTextEditingController.text,
      'confirmed_password': confirmedPasswordTextEditingController.text,
      'cate_id': widget.cateArr.join(','),
      'city_pid': await PersistentStorage().getStorage('cityPid'),
      'city_cid': await PersistentStorage().getStorage('cityCid'),
      'city_id': await PersistentStorage().getStorage('cityQid'),
      'location_id': await PersistentStorage().getStorage('region'),
    };
    var json =
        await DioManager().kkRequest(Address.userCreate, bodyParams: params);
    if (json['code'] == 200) {
      Get.back();
      Get.to(VerifiedEmailPage(emailTextEditingController.text));
      BotToast.showText(text: '注册成功');
      await PersistentStorage()
          .setStorage('password', passwordTextEditingController.text);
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
                      padding: const EdgeInsets.only(left: 35, top: 15),
                      child: RichText(
                        text: TextSpan(
                            text: '${I18nContent.signupLabel.tr} ',
                            style: baseColor.textTheme.headlineSmall!
                                .copyWith(color: Colors.black, fontSize: 17),
                            children: [
                              TextSpan(
                                  text: I18nContent.individualBuyer.tr,
                                  style: baseColor.textTheme.headlineSmall!
                                      .copyWith(color: kDTCloud700))
                            ]),
                      ),
                    ),
                    // Container(
                    //   padding:
                    //   const EdgeInsets.only(left: 35, right: 55, top: 15),
                    //   child: Center(
                    //       child: Text(
                    //         I18nContent.pleaseYouRegisteredEmailAndPassword.tr,
                    //         style: baseColor.textTheme.titleLarge!
                    //             .copyWith(color: kDTCloudGray),
                    //       )),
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
                        controller: nickNameTextEditingController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),
                    verify == false
                        ? SizedBox.shrink()
                        : nickNameTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),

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
                        controller: userNameTextEditingController,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),
                    verify == false
                        ? SizedBox.shrink()
                        : userNameTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),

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
                              controller: phoneTextEditingController,
                              decoration:
                                  InputDecoration(border: InputBorder.none),
                            ),
                          ),
                        ),
                      ],
                    ),
                    verify == false
                        ? SizedBox.shrink()
                        : phoneTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),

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
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.all(Radius.circular(5))),
                      margin: EdgeInsets.only(left: 30, right: 35),
                      padding: EdgeInsets.only(left: 15),
                      child: TextField(
                        keyboardType: TextInputType.emailAddress,
                        controller: emailTextEditingController,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    // Container(
                    //   margin: EdgeInsets.only(left: 35, top: 25),
                    //   child: Text(
                    //     I18nContent.location.tr,
                    //     style: baseColor.textTheme.headlineSmall!
                    //         .copyWith(color: Colors.black),
                    //   ),
                    // ),
                    // const SizedBox(
                    //   height: 10,
                    // ),
                    // Container(
                    //   decoration: BoxDecoration(
                    //       color: Colors.grey.shade200,
                    //       borderRadius: BorderRadius.all(Radius.circular(5))),
                    //   margin: EdgeInsets.only(left: 30, right: 35),
                    //   padding: EdgeInsets.only(left: 15),
                    //   child: TextField(
                    //     keyboardType: TextInputType.text,
                    //     controller: locationTextEditingController,
                    //     textInputAction: TextInputAction.done,
                    //     decoration: InputDecoration(
                    //         border: InputBorder.none),
                    //   ),
                    // ),

                    verify == false
                        ? SizedBox.shrink()
                        : emailTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),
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
                        controller: passwordTextEditingController,
                        obscureText: true,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),

                    verify == false
                        ? SizedBox.shrink()
                        : passwordTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),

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
                        controller: confirmedPasswordTextEditingController,
                        obscureText: true,
                        decoration: InputDecoration(border: InputBorder.none),
                      ),
                    ),
                    verify == false
                        ? SizedBox.shrink()
                        : confirmedPasswordTextEditingController.text.isEmpty
                            ? errorText()
                            : SizedBox.shrink(),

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
                    ),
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
                    //         width: Get.width -100,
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
                      verify = true;
                      if (passwordTextEditingController.text !=
                          confirmedPasswordTextEditingController.text) {
                        BotToast.showText(text: '兩次密碼不一致');
                        return;
                      }
                      setState(() {});
                      requestDataWithRegister();
                      // Get.to(VerificationCodePage());
                    },
                    color: kDTCloud700,
                    minWidth: Get.width - 80,
                    height: 45,
                    shape: RoundedRectangleBorder(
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
        ));
  }

  errorText() {
    return Padding(
      padding: EdgeInsets.only(
        left: 35,
      ),
      child: Text(
        I18nContent.errorText.tr,
        style: const TextStyle(fontSize: 12, color: Colors.red),
      ),
    );
  }
}
