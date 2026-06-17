
import 'package:get/get.dart';

class AppController extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    _initServices();
  }

  Future<void> _initServices() async {
    // await SupabaseService.init();
  }
}
