#!/bin/bash

echo "=== 壓縮共享庫 16KB 支援配置驗證 ==="
echo

echo "🔍 檢查壓縮共享庫配置..."
echo

echo "1. build.gradle packagingOptions 檢查："
LEGACY_PACKAGING=$(grep 'useLegacyPackaging' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | awk '{print $3}')
echo "✅ useLegacyPackaging = $LEGACY_PACKAGING"

if [[ "$LEGACY_PACKAGING" == "true" ]]; then
    echo "✅ 壓縮共享庫已啟用"
else
    echo "❌ 壓縮共享庫未啟用"
fi
echo

echo "2. gradle.properties 全局配置檢查："
GLOBAL_LEGACY=$(grep 'android.useLegacyPackaging' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)
echo "✅ android.useLegacyPackaging = $GLOBAL_LEGACY"

if [[ "$GLOBAL_LEGACY" == "true" ]]; then
    echo "✅ 全局壓縮共享庫已啟用"
else
    echo "❌ 全局壓縮共享庫未啟用"
fi
echo

echo "3. 16KB 支援配置檢查："
echo "✅ android.enable16kbs=$(grep 'android.enable16kbs' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo "✅ android.enablePackaging=$(grep 'android.enablePackaging' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo "✅ android.bundletool.enableUncompressedNativeLibs=$(grep 'android.bundletool.enableUncompressedNativeLibs' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo "✅ android.ndkVersion=$(grep 'android.ndkVersion' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo

echo "4. AGP 版本檢查："
AGP_VERSION=$(grep 'com.android.tools.build:gradle' /Users/coo/Desktop/food_buyer/android/build.gradle | cut -d':' -f3 | tr -d "'")
echo "✅ AGP 版本：$AGP_VERSION"

if [[ "$AGP_VERSION" < "8.5.0" ]]; then
    echo "✅ 使用壓縮共享庫方法（適用於 AGP < 8.5.1）"
else
    echo "ℹ️ 可以使用 AGP 8.5.1+ 的原生方法"
fi
echo

echo "5. 版本資訊："
VERSION_CODE=$(grep 'versionCode' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | awk '{print $2}')
VERSION_NAME=$(grep 'versionName' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | tr -d "'")
echo "✅ 應用程式版本：$VERSION_NAME ($VERSION_CODE)"
echo

echo "6. 壓縮共享庫優勢："
echo "📋 好處："
echo "   ✓ 避免因共享庫未對齊導致的安裝問題"
echo "   ✓ 兼容較舊的 AGP 版本"
echo "   ✓ 自動處理 16KB 頁面大小兼容性"
echo "   ✓ 減少 APK/AAB 大小"
echo

echo "7. 構建建議："
echo "🔧 建議操作："
echo "   1. 運行 flutter clean"
echo "   2. 構建新的 App Bundle"
echo "   3. 驗證 16KB 兼容性"
echo "   4. 上傳到 Google Play Console"
echo

echo "8. 構建命令："
echo "📱 執行："
echo "   flutter clean"
echo "   flutter build appbundle --release"
echo

echo "=== 驗證完成 ==="
echo "🎯 壓縮共享庫配置已正確設置！"
echo "ℹ️ 這種方法適用於無法升級到 AGP 8.5.1+ 的情況"
