package io.ionic.starter;

import android.webkit.WebSettings;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(android.os.Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        configureWebViewMixedContent();
    }

    @Override
    public void onStart() {
        super.onStart();
        configureWebViewMixedContent();
    }

    private void configureWebViewMixedContent() {
        if (getBridge() != null && getBridge().getWebView() != null) {
            getBridge()
                .getWebView()
                .getSettings()
                .setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        }
    }
}
