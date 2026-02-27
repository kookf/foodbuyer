import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/pages/login_modules/register_modules/sign_up_enterprise_buyer_page.dart';
import 'package:food_buyer/pages/login_modules/register_modules/sign_up_supplier_page.dart';

import '../../../lang/message.dart';
import '../../../services/dio_manager.dart';
import 'cate_page.dart';
import 'package:get/get.dart';
class InterestedCatePage extends StatefulWidget {


  int? goType; /// 0 跳轉供應商，1 跳轉商業買家
  List cateArr;

   InterestedCatePage(this.goType,this.cateArr,{Key? key}) : super(key: key);

  @override
  State<InterestedCatePage> createState() => _InterestedCatePageState();
}

class _InterestedCatePageState extends State<InterestedCatePage> {

  CateModel? _cateModel;
  requestDataWithCateList()async{
    var json = await DioManager().kkRequest(Address.supplierCate2);

    CateModel model = CateModel.fromJson(json);

    _cateModel = model;
    setState(() {

    });
  }
  List interestedCateArr = [];
  List interestedCateNameArr = [];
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
          title: Text(I18nContent.selectAcategoryofinterest.tr),

          actions: [
            TextButton(onPressed: (){

              interestedCateArr.clear();
              for(int i = 0;i<_cateModel!.data!.list!.length;i++){
                if(_cateModel!.data!.list![i].select==true){
                  interestedCateArr.add(_cateModel!.data!.list![i].cateId);
                  interestedCateNameArr.add(_cateModel!.data!.list![i].cateName);
                }else if(_cateModel!.data!.list![i].select==false){
                  interestedCateArr.remove(_cateModel!.data!.list![i].cateId);
                  interestedCateNameArr.remove(_cateModel!.data!.list![i].cateName);
                }
              }
              if(interestedCateArr.isEmpty){
                BotToast.showText(text: '至少選擇一個分類');
                return;
              }
              widget.goType ==0?
              Get.to(SignUpSupplierPage(widget.cateArr,interestedCateArr)):
              Get.to(SignUpEnterPriseBuyerPage(widget.cateArr,interestedCateArr));
              print(interestedCateArr);
            }, child: Text(I18nContent.enterLabel.tr))
          ],
        ),
        body: Column(
          children: [
            Expanded(child:cateList1(),

            ),
            Container(
              height: 55,
              child: MaterialButton(onPressed: (){
              },),
            )
          ],
        )
    );
  }
  Widget cateList1(){
    return ListView.builder(itemBuilder: (context,index){
      return Column(
        children: [
          Container(
            child: ListTile(
              onTap: (){
                _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
                setState(() {

                });
              },
              title: Text('${_cateModel?.data?.list?[index].cateName}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(),
              ),
              trailing: _cateModel!.data!.list![index].select==true?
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
