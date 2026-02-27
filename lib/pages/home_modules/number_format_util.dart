class NumberFormatUtil {
  static String formatCount(int? count) {
    if (count == null || count < 0) return '0';

    if (count >= 10000) {
      double wan = count / 10000.0;
      if (wan == wan.toInt()) {
        return '${wan.toInt()}万';
      } else {
        return '${wan.toStringAsFixed(1)}萬';
      }
    } else if (count >= 1000) {
      double qian = count / 1000.0;
      if (qian == qian.toInt()) {
        return '${qian.toInt()}千';
      } else {
        return '${qian.toStringAsFixed(1)}千';
      }
    } else {
      return count.toString();
    }
  }
}
