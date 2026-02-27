import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../common/foodbuyer_colors.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../login_modules/cate_modules/cate_page.dart';

class UpdateCatePage extends StatefulWidget {
  const UpdateCatePage({Key? key}) : super(key: key);

  @override
  State<UpdateCatePage> createState() => _UpdateCatePageState();
}

class _UpdateCatePageState extends State<UpdateCatePage> {
  
  
  
  // requestDataWithUserCate()async{
  //
  //   var json = await DioManager().kkRequest(Address.userCate);
  //
  // }
  
  

  /// 列表
  CateModel? _cateModel;
  requestDataWithCateList()async{
    var json = await DioManager().kkRequest(Address.userCate);

    CateModel model = CateModel.fromJson(json);

    _cateModel = model;
    setState(() {

    });
  }

  /// 更新

  requestDataWithUpdate(var cateIds)async{
    var params = {
      'cate_ids':cateIds
    };
    var json = await DioManager().kkRequest(Address.supplierUpdateCate,bodyParams: params);
    // BotToast.showText(text: json['message']);
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
      Get.back();
    }else{

    }


  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCateList();

    // requestDataWithUserCate();
  }

  List cateArr = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(I18nContent.settings.tr),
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
        ),
        body: Column(
          children: [
            Expanded(child:cateList1(),
              // ListView.builder(
              //   itemBuilder: (context,index){
              //   return GestureDetector(
              //     onTap: (){
              //       _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
              //
              //       print('object');
              //       setState(() {
              //
              //       });
              //
              //     },
              //     child: Container(
              //       child: ListTile(
              //         title: Text('${_cateModel?.data?.list?[index].cateName}'),
              //         trailing:
              //      _cateModel!.data!.list![index].select==true?
              //         Image.asset('images/ic_checked.png',width: 15,height: 15,):
              //         Image.asset('images/ic_check.png',width: 15,height: 15,),
              //       ),
              //     ),
              //   );
              // },
              //   itemCount: _cateModel?.data?.list?.length??0,),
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


  Widget CataList(){
    return GridView.builder(
        padding: EdgeInsets.all(15),
        gridDelegate:
        SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,mainAxisSpacing: 5,crossAxisSpacing: 5
        ),itemCount: _cateModel?.data?.list?.length??0,
        itemBuilder: (context,index){
          return GestureDetector(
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
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(12))
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: Colors.grey.shade200,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          margin: EdgeInsets.all(0),
                          child: CachedNetworkImage(
                            // width: 55,
                            height: 120,
                            imageUrl: '${Address.storage}/${_cateModel?.data?.list?[index].cate_image}',
                            fit: BoxFit.fill,
                            errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                          ),
                        ),
                        Container(
                          alignment: Alignment.bottomCenter,
                          height: 30,
                          color: kDTCloud500,
                          child: Align(
                            alignment: Alignment.center,
                            child: Text('${_cateModel?.data?.list?[index].cateName}',
                              style: Theme.of(context).textTheme.labelLarge!.copyWith(
                                  color: Colors.white
                              ),
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8,right: 8,),
                    child: Align(
                      alignment: Alignment.topRight,
                      child:_cateModel!.data!.list![index].selected==1?
                      Image.asset('images/ic_cate_check.png',
                        width: 30,height: 30,):
                      Image.asset('images/ic_check.png',
                        width: 30,height: 30,),
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }
}
