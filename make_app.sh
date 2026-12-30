#!/bin/bash
# Writes the Sky Fury Android project into the folder app_src
set -e
mkdir -p app_src && cd app_src
M=app/src/main
J=$M/java/com/sbwebstudio/skyfury
mkdir -p $J $M/assets $M/res/values $M/res/drawable $M/res/mipmap-anydpi $M/res/mipmap-anydpi-v26
# The app is always played by touch, so the touch buttons are always on
sed -e 's/@media(pointer:coarse){/@media all{/' -e 's/matchMedia("(pointer:coarse)").matches/true/' ../SkyFury_Laptop.html > $M/assets/index.html
! grep -q 'pointer:coarse' $M/assets/index.html
cat > settings.gradle <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement {
  repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
  repositories { google(); mavenCentral() }
}
rootProject.name = 'SkyFury'
include ':app'
EOF
cat > build.gradle <<'EOF'
plugins { id 'com.android.application' version '8.13.2' apply false }
EOF
cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
# Real AdMob codes: used only in the release version for Play Store.
# Debug builds always use Google's test ads.
ADMOB_APP_ID=ca-app-pub-2794781764220334~2189081303
ADMOB_REWARDED_ID=ca-app-pub-2794781764220334/8554344951
ADMOB_INTERSTITIAL_ID=ca-app-pub-2794781764220334/7321776452
VERSION_CODE=1
VERSION_NAME=1.0
EOF
cat > app/build.gradle <<'EOF'
plugins { id 'com.android.application' }
def cfg = { t, app, rew, inter ->
  t.manifestPlaceholders = [admobAppId: app]
  t.buildConfigField 'String', 'REWARDED_ID', '"' + rew + '"'
  t.buildConfigField 'String', 'INTERSTITIAL_ID', '"' + inter + '"'
}
android {
  namespace 'com.sbwebstudio.skyfury'
  compileSdk 36
  defaultConfig {
    applicationId 'com.sbwebstudio.skyfury'
    minSdk 24
    targetSdk 36
    versionCode project.property('VERSION_CODE') as int
    versionName project.property('VERSION_NAME')
  }
  buildFeatures { buildConfig true }
  compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
  }
  buildTypes {
    debug { cfg(delegate, 'ca-app-pub-3940256099942544~3347511713', 'ca-app-pub-3940256099942544/5224354917', 'ca-app-pub-3940256099942544/1033173712') }
    release { cfg(delegate, project.property('ADMOB_APP_ID'), project.property('ADMOB_REWARDED_ID'), project.property('ADMOB_INTERSTITIAL_ID')) }
  }
}
dependencies {
  implementation 'com.google.android.gms:play-services-ads:25.5.0'
  implementation 'com.google.android.ump:user-messaging-platform:4.0.0'
}
EOF
cat > $M/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.INTERNET" />
  <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
  <uses-feature android:glEsVersion="0x00030000" android:required="true" />
  <application android:label="@string/app_name" android:icon="@mipmap/ic_launcher" android:allowBackup="true" android:appCategory="game"
    android:hardwareAccelerated="true" android:enableOnBackInvokedCallback="false" android:theme="@style/SkyFury">
    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="${admobAppId}" />
    <activity android:name=".MainActivity" android:exported="true" android:launchMode="singleTask" android:screenOrientation="sensorLandscape"
      android:configChanges="orientation|screenSize|smallestScreenSize|screenLayout|keyboard|keyboardHidden|navigation|uiMode|density">
      <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
      </intent-filter>
    </activity>
  </application>
</manifest>
EOF
echo '<?xml version="1.0" encoding="utf-8"?><resources><string name="app_name">Sky Fury</string></resources>' > $M/res/values/strings.xml
cat > $M/res/values/styles.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <color name="ground">#0B1018</color>
  <style name="SkyFury" parent="android:Theme.Material.NoActionBar.Fullscreen">
    <item name="android:windowBackground">@color/ground</item>
    <item name="android:statusBarColor">@android:color/transparent</item>
    <item name="android:navigationBarColor">@android:color/transparent</item>
  </style>
</resources>
EOF
cat > $M/res/drawable/ic_front.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
  <path android:fillColor="#F4EFE2" android:pathData="M54,22 L58,38 L60,50 L82,68 L82,74 L60,69 L59,76 L68,84 L68,88 L56,85 L52,85 L40,88 L40,84 L49,76 L48,69 L26,74 L26,68 L48,50 L50,38 Z" />
  <path android:fillColor="#FF9D2E" android:pathData="M51,86 L57,86 L54,96 Z M76,63.1 L82,68 L82,74 L76,72.6 Z M32,63.1 L26,68 L26,74 L32,72.6 Z" />
  <path android:fillColor="#0B1018" android:pathData="M54,37 L56,46 L54,52 L52,46 Z" />
</vector>
EOF
echo '<?xml version="1.0" encoding="utf-8"?><adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@color/ground" /><foreground android:drawable="@drawable/ic_front" /></adaptive-icon>' > $M/res/mipmap-anydpi-v26/ic_launcher.xml
echo '<?xml version="1.0" encoding="utf-8"?><layer-list xmlns:android="http://schemas.android.com/apk/res/android"><item android:drawable="@color/ground" /><item android:drawable="@drawable/ic_front" /></layer-list>' > $M/res/mipmap-anydpi/ic_launcher.xml
cat > $J/MainActivity.java <<'EOF'
package com.sbwebstudio.skyfury;
import android.app.Activity;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.view.*;
import android.webkit.*;
import java.io.ByteArrayInputStream;
import java.io.IOException;
/** Shows the game (assets/index.html) full screen. The advert code is in GameAds. */
public class MainActivity extends Activity {
  // The page is served from inside the app under this address, so saved progress stays put.
  private static final String HOST = "skyfury.localhost";
  private WebView web;
  private GameAds ads;
  @Override protected void onCreate(Bundle saved) {
    super.onCreate(saved);
    Window w = getWindow();
    w.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    if (Build.VERSION.SDK_INT >= 28) {
      WindowManager.LayoutParams p = w.getAttributes();
      p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
      w.setAttributes(p);
    }
    web = new WebView(this);
    web.setBackgroundColor(Color.rgb(11, 16, 24));
    web.setOverScrollMode(View.OVER_SCROLL_NEVER);
    web.setHapticFeedbackEnabled(false);
    web.setOnLongClickListener(v -> true);
    WebSettings s = web.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    s.setMediaPlaybackRequiresUserGesture(false);
    s.setAllowFileAccess(false);
    s.setAllowContentAccess(false);
    s.setTextZoom(100);
    web.setWebViewClient(new Client());
    setContentView(web, new ViewGroup.LayoutParams(-1, -1));
    ads = new GameAds(this, web);
    web.addJavascriptInterface(ads, "SkyAds");
    web.loadUrl("https://" + HOST + "/index.html");
    ads.start();
    fullScreen();
  }
  private class Client extends WebViewClient {
    @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
      if (!HOST.equals(r.getUrl().getHost())) return null;
      if ("/index.html".equals(r.getUrl().getPath())) {
        try { return new WebResourceResponse("text/html", "utf-8", getAssets().open("index.html")); }
        catch (IOException e) { /* falls through to the empty answer */ }
      }
      return new WebResourceResponse("text/plain", "utf-8", new ByteArrayInputStream(new byte[0]));
    }
    @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
      return !HOST.equals(r.getUrl().getHost());
    }
    @Override public boolean onRenderProcessGone(WebView v, RenderProcessGoneDetail d) { recreate(); return true; }
  }
  @SuppressWarnings("deprecation") private void fullScreen() {
    View d = getWindow().getDecorView();
    if (Build.VERSION.SDK_INT >= 30) {
      getWindow().setDecorFitsSystemWindows(false);
      WindowInsetsController c = d.getWindowInsetsController();
      if (c != null) {
        c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
        c.hide(WindowInsets.Type.systemBars());
      }
    } else d.setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
        | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
  }
  @Override public void onWindowFocusChanged(boolean focus) { super.onWindowFocusChanged(focus); if (focus) fullScreen(); }
  @Override protected void onPause() {
    web.evaluateJavascript("window.onSkyPause&&onSkyPause(true)", null);
    web.onPause();
    super.onPause();
  }
  @Override protected void onResume() {
    super.onResume();
    web.onResume();
    web.evaluateJavascript("window.onSkyPause&&onSkyPause(false)", null);
  }
  @SuppressWarnings("deprecation") @Override public void onBackPressed() {
    web.evaluateJavascript("!!(window.onSkyBack&&onSkyBack())", done -> { if (!"true".equals(done)) finish(); });
  }
  @Override protected void onDestroy() {
    ads.stop();
    ((ViewGroup) web.getParent()).removeView(web);
    web.destroy();
    super.onDestroy();
  }
}
EOF
cat > $J/GameAds.java <<'EOF'
package com.sbwebstudio.skyfury;
import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.interstitial.InterstitialAd;
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;
import java.util.concurrent.atomic.AtomicBoolean;
/** AdMob for the game. The page calls these methods as window.SkyAds. */
public class GameAds {
  private final Activity act;
  private final WebView web;
  private final Handler ui = new Handler(Looper.getMainLooper());
  private final AtomicBoolean started = new AtomicBoolean();
  private ConsentInformation consent;
  private RewardedAd rewarded;
  private InterstitialAd inter;
  private volatile boolean rewardedReady, privacyNeeded, stopped;
  private int misses;
  GameAds(Activity a, WebView w) { act = a; web = w; }
  /** Asks for consent where the law needs it, then starts AdMob. */
  void start() {
    consent = UserMessagingPlatform.getConsentInformation(act);
    consent.requestConsentInfoUpdate(act, new ConsentRequestParameters.Builder().build(),
      () -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(act, err -> afterConsent()), err -> afterConsent());
    if (consent.canRequestAds()) begin();
  }
  void stop() { stopped = true; ui.removeCallbacksAndMessages(null); }
  private void afterConsent() {
    privacyNeeded = consent.getPrivacyOptionsRequirementStatus() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
    js("window.onSkyPrivacy&&onSkyPrivacy()");
    if (consent.canRequestAds()) begin();
  }
  private void begin() {
    if (started.getAndSet(true)) return;
    new Thread(() -> MobileAds.initialize(act.getApplicationContext(), status -> ui.post(() -> { loadRewarded(); loadInterstitial(); }))).start();
  }
  private void retry(Runnable r) { misses++; ui.postDelayed(r, Math.min(300, 15L << Math.min(misses, 5)) * 1000); }
  private void loadRewarded() {
    if (stopped) return;
    RewardedAd.load(act, BuildConfig.REWARDED_ID, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
      @Override public void onAdLoaded(RewardedAd ad) { rewarded = ad; rewardedReady = true; misses = 0; }
      @Override public void onAdFailedToLoad(LoadAdError e) { rewarded = null; rewardedReady = false; retry(() -> loadRewarded()); }
    });
  }
  private void loadInterstitial() {
    if (stopped) return;
    InterstitialAd.load(act, BuildConfig.INTERSTITIAL_ID, new AdRequest.Builder().build(), new InterstitialAdLoadCallback() {
      @Override public void onAdLoaded(InterstitialAd ad) { inter = ad; misses = 0; }
      @Override public void onAdFailedToLoad(LoadAdError e) { inter = null; retry(() -> loadInterstitial()); }
    });
  }
  @JavascriptInterface public boolean rewardedReady() { return rewardedReady; }
  @JavascriptInterface public void showRewarded() {
    ui.post(() -> {
      if (rewarded == null || stopped) { js("onSkyAd(false)"); return; }
      RewardedAd ad = rewarded;
      rewarded = null; rewardedReady = false;
      boolean[] won = {false};
      ad.setFullScreenContentCallback(new FullScreenContentCallback() {
        @Override public void onAdDismissedFullScreenContent() { js("onSkyAd(" + won[0] + ")"); loadRewarded(); }
        @Override public void onAdFailedToShowFullScreenContent(AdError e) { js("onSkyAd(false)"); loadRewarded(); }
      });
      ad.show(act, item -> won[0] = true);
    });
  }
  @JavascriptInterface public void showInterstitial() {
    ui.post(() -> {
      if (inter == null || stopped) return;
      InterstitialAd ad = inter;
      inter = null;
      ad.setFullScreenContentCallback(new FullScreenContentCallback() {
        @Override public void onAdDismissedFullScreenContent() { loadInterstitial(); }
        @Override public void onAdFailedToShowFullScreenContent(AdError e) { loadInterstitial(); }
      });
      ad.show(act);
    });
  }
  @JavascriptInterface public boolean privacyNeeded() { return privacyNeeded; }
  @JavascriptInterface public void showPrivacy() { ui.post(() -> UserMessagingPlatform.showPrivacyOptionsForm(act, err -> { })); }
  private void js(String code) { ui.post(() -> { if (!stopped) web.evaluateJavascript(code, null); }); }
}
EOF
# Real app icon
rm $M/res/drawable/ic_front.xml; mkdir -p $M/res/drawable-nodpi
base64 -d > $M/res/drawable-nodpi/ic_front.webp <<EOF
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
EOF
