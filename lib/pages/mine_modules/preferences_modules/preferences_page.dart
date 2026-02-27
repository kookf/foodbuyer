import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:get/get.dart';

import '../../../services/dio_manager.dart';
import '../../login_modules/cate_modules/cate_page.dart';

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({Key? key}) : super(key: key);

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {


  /// 列表
  CateModel? _cateModel;
  requestDataWithCateList()async{

    var params= {
      'user':'1'
    };
    var json = await DioManager().kkRequest(Address.userCate,bodyParams: params);

    CateModel model = CateModel.fromJson(json);

    _cateModel = model;
    setState(() {

    });
  }

  /// 更新
  requestDataWithUpdate(var cateIds)async{
    var params = {
      'cate_ids':cateIds,
      'user':'1'
    };
    var json = await DioManager().kkRequest(Address.supplierUpdateCate,bodyParams: params);
    // BotToast.showText(text: json['message']);
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
      Get.back();
    }else{

    }


  }
  List cateArr = [];


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCateList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(onPressed: (){

            cateArr.clear();
            for(int i = 0;i<_cateModel!.data!.list!.length;i++){
              if(_cateModel!.data!.list![i].selected==1){
                cateArr.add(_cateModel!.data!.list![i].cateId);
              }else if(_cateModel!.data!.list![i].select==0){
                cateArr.remove(_cateModel!.data!.list![i].cateId);
              }
            }
            if(cateArr.isEmpty){
              BotToast.showText(text: '至少選擇一個分類');
              return;
            }
            print(cateArr);
            requestDataWithUpdate(cateArr.join(','));
          }, child: Text(I18nContent.enterLabel.tr))

        ],
        title: Text(I18nContent.preferences.tr),
      ),
      body:cateList1(),
    );
  }

  Widget cateList1(){
    return ListView.builder(itemBuilder: (context,index){
      return Column(
        children: [
          Container(
            child: ListTile(
              onTap: (){
                if(_cateModel!.data!.list![index].selected==0){
                  _cateModel!.data!.list![index].selected = 1;
                }else{
                  _cateModel!.data!.list![index].selected = 0;
                }
                // _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
                print('object');
                setState(() {
                });
              },
              title: Text('${_cateModel?.data?.list?[index].cateName}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(),
              ),
              trailing: _cateModel!.data!.list![index].selected==1?
              Image.asset('images/ic_cate_check.png',
                width: 25,height: 25,):
              Image.asset('images/ic_check.png',
                width: 25,height: 25,),
            ),
          ),
          Container(
            height: 0.2,
            color: Colors.grey,
          )
        ],
      );
    },itemCount: _cateModel?.data?.list?.length??0,);
  }
}
