class PreventDoubleTap {
  static int timeOld = 0;
  static onDoubleTap({int interval = 2000}) {
    int timeNew = DateTime.timestamp().millisecondsSinceEpoch;
    if (timeNew - timeOld < interval) {
      return false;
    }
    timeOld = timeNew;
    return true;
  }
}
