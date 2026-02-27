import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
class UserAgreementPage extends StatefulWidget {
  const UserAgreementPage({Key? key}) : super(key: key);

  @override
  State<UserAgreementPage> createState() => _UserAgreementPageState();
}

class _UserAgreementPageState extends State<UserAgreementPage> {


  String body = '';
  
  requestData()async{
    var json = await DioManager().kkRequest(Address.platformPrivacy);
    body = json['data']['body'];
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestData();
  }
  
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.termsAndAgreement.tr),
      ),
      body: ListView(
        padding: EdgeInsets.only(left: 15,right: 15,top: 25,bottom: 15),
        children: [
          HtmlWidget(
            '${body}'
          ),
        ],
      ),
    );
  }
}
