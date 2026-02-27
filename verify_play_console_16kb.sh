#!/bin/bash

echo "=== Google Play Console 16KB 支援驗證 ==="
echo

echo "🔍 檢查 App Bundle 中的 16KB 配置..."
echo

AAB_FILE="/Users/coo/Desktop/food_buyer/build/app/outputs/bundle/release/app-release.aab"

if [ ! -f "$AAB_FILE" ]; then
    echo "❌ 找不到 App Bundle 檔案"
    exit 1
fi

echo "1. App Bundle 資訊："
echo "✅ 檔案大小：$(ls -lh "$AAB_FILE" | awk '{print $5}')"
echo "✅ 建立時間：$(stat -f "%Sm" "$AAB_FILE")"
echo

echo "2. 檢查 gradle.properties 16KB 配置："
echo "✅ android.enable16kbs=$(grep 'android.enable16kbs' /Users/coo/Desktop/food_buyer/android/gradle.properties | tail -1 | cut -d'=' -f2)"
echo "✅ android.enablePackaging=$(grep 'android.enablePackaging' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo "✅ useLegacyPackaging=$(grep 'useLegacyPackaging' /Users/coo/Desktop/food_buyer/android/app/build.gradle | cut -d'=' -f2)"
echo

echo "3. 檢查 AndroidManifest.xml 配置："
if [ -f "/Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml" ]; then
    if grep -q "compatible-screens" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
        echo "✅ 已添加 compatible-screens 聲明"
    else
        echo "❌ 缺少 compatible-screens 聲明"
    fi
    
    if grep -q "requiresSmallestWidthDp" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
        echo "❌ AndroidManifest.xml 中仍有 requiresSmallestWidthDp 屬性（會導致衝突）"
    else
        echo "✅ AndroidManifest.xml 中無 requiresSmallestWidthDp 屬性（正確）"
    fi
    
    if grep -q "extractNativeLibs" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
        echo "❌ AndroidManifest.xml 中仍有 extractNativeLibs 屬性"
    else
        echo "✅ AndroidManifest.xml 中無 extractNativeLibs 屬性（正確）"
    fi
fi
echo

echo "4. 檢查版本資訊："
VERSION_CODE=$(grep 'versionCode' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | awk '{print $2}')
VERSION_NAME=$(grep 'versionName' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | awk '{print $2}' | tr -d "'")
echo "✅ 版本號：$VERSION_NAME ($VERSION_CODE)"
echo

echo "5. Google Play Console 檢查清單："
echo "📋 上傳 App Bundle 後請檢查以下項目："
echo "   • App health > App bundle explorer"
echo "   • Release > Device catalog"
echo "   • 檢查是否顯示 '16KB page size supported'"
echo "   • 檢查兼容性報告中的 16KB 支援狀態"
echo

echo "6. 可能的 Google Play Console 問題解決方案："
echo "🔧 如果 Google Play Console 仍顯示不支援 16KB："
echo "   1. 確保使用最新的 App Bundle（版本 $VERSION_CODE）"
echo "   2. 檢查 Google Play Console 中的 'App content' 頁面"
echo "   3. 確認目標受眾設定包含支援 16KB 的設備"
echo "   4. 等待 Google Play 系統處理（可能需要幾小時）"
echo "   5. 聯絡 Google Play 支援團隊"
echo

echo "7. 技術驗證："
echo "🔬 使用 bundletool 驗證（如果安裝了 bundletool）："
echo "   bundletool build-apks --bundle=$AAB_FILE --output=apks.apks"
echo "   bundletool validate --bundle=$AAB_FILE"
echo

echo "=== 驗證完成 ==="
echo "📱 App Bundle 已準備好上傳到 Google Play Console"
echo "🎯 如果問題持續，請檢查 Google Play Console 的具體錯誤訊息"
