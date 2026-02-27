#!/bin/bash

echo "=== 完整 16KB 頁面大小支援檢查 ==="
echo

AAB_FILE="/Users/coo/Desktop/food_buyer/build/app/outputs/bundle/release/app-release.aab"

echo "🔍 檢查所有 16KB 相關配置..."
echo

echo "1. gradle.properties 配置檢查："
echo "✅ android.enable16kbs=$(grep -c 'android.enable16kbs=true' /Users/coo/Desktop/food_buyer/android/gradle.properties)"
echo "✅ android.enablePackaging=$(grep 'android.enablePackaging' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo "✅ android.bundletool.enableUncompressedNativeLibs=$(grep 'android.bundletool.enableUncompressedNativeLibs' /Users/coo/Desktop/food_buyer/android/gradle.properties | cut -d'=' -f2)"
echo

echo "2. build.gradle 配置檢查："
echo "✅ useLegacyPackaging=$(grep 'useLegacyPackaging' /Users/coo/Desktop/food_buyer/android/app/build.gradle | cut -d'=' -f2)"
if grep -q "bundle {" /Users/coo/Desktop/food_buyer/android/app/build.gradle; then
    echo "✅ 已添加 bundle 配置區塊"
else
    echo "❌ 缺少 bundle 配置區塊"
fi
echo

echo "3. AndroidManifest.xml 檢查："
if grep -q "compatible-screens" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
    echo "✅ compatible-screens 聲明存在"
else
    echo "❌ 缺少 compatible-screens 聲明"
fi

if grep -q "requiresSmallestWidthDp" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
    echo "❌ 仍有 requiresSmallestWidthDp（衝突）"
else
    echo "✅ 無 requiresSmallestWidthDp 衝突"
fi

if grep -q "extractNativeLibs" /Users/coo/Desktop/food_buyer/android/app/src/main/AndroidManifest.xml; then
    echo "❌ 仍有 extractNativeLibs（衝突）"
else
    echo "✅ 無 extractNativeLibs 衝突"
fi
echo

echo "4. App Bundle 檔案檢查："
if [ -f "$AAB_FILE" ]; then
    echo "✅ App Bundle 存在：$(ls -lh "$AAB_FILE" | awk '{print $5}')"
    echo "✅ 建立時間：$(stat -f "%Sm" "$AAB_FILE")"
    
    # 檢查 App Bundle 內容
    echo "🔍 檢查 App Bundle 內容..."
    unzip -l "$AAB_FILE" | grep -E "base\.zip|lib/" | head -5
else
    echo "❌ App Bundle 不存在"
fi
echo

echo "5. 版本資訊："
VERSION_CODE=$(grep 'versionCode' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | awk '{print $2}')
VERSION_NAME=$(grep 'versionName' /Users/coo/Desktop/food_buyer/android/app/build.gradle | grep -v '//' | tr -d "'")
echo "✅ 版本：$VERSION_NAME ($VERSION_CODE)"
echo

echo "6. AGP 版本檢查："
AGP_VERSION=$(grep 'com.android.tools.build:gradle' /Users/coo/Desktop/food_buyer/android/build.gradle | cut -d':' -f3)
echo "✅ AGP 版本：$AGP_VERSION"
if [[ "$AGP_VERSION" > "8.0" ]]; then
    echo "✅ AGP 版本支援 16KB"
else
    echo "❌ AGP 版本可能不支援 16KB"
fi
echo

echo "7. 可能的解決方案："
echo "🔧 如果 Google Play Console 仍顯示不支援 16KB："
echo "   1. 確保上傳最新版本（版本 $VERSION_CODE）"
echo "   2. 檢查 Google Play Console 的 'App content' > 'Target audience'"
echo "   3. 等待 24-48 小時讓系統處理"
echo "   4. 嘗試聯絡 Google Play 支援"
echo "   5. 檢查是否有其他原生庫需要特殊處理"
echo

echo "8. 進階驗證（如果安裝了 bundletool）："
echo "   bundletool validate --bundle=$AAB_FILE"
echo "   bundletool build-apks --bundle=$AAB_FILE --output=test.apks"
echo

echo "=== 檢查完成 ==="
echo "📱 如果所有配置都正確，問題可能在於 Google Play 系統處理時間"
