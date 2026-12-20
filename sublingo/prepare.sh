set -eu
flutter create --no-pub --project-name sublingo --org ai.sublingo --platforms android,windows ../generated
cp -R ../generated/android ../generated/windows .
sed -i 's/android:label="sublingo"/android:label="SubLingo AI"/; /<manifest /a\    <uses-permission android:name="android.permission.INTERNET" />' android/app/src/main/AndroidManifest.xml
sed -i 's/L"sublingo"/L"SubLingo AI"/' windows/runner/main.cpp
