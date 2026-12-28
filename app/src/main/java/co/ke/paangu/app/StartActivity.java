package co.ke.paangu.app;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.NetworkRequest;
import android.os.Bundle;
import android.widget.Toast;

import com.google.androidbrowserhelper.trusted.LauncherActivity;

/** Opens Paangu. Without internet it says so, and opens Paangu by itself when the internet is back. */
public class StartActivity extends Activity {
    private ConnectivityManager.NetworkCallback waiting;
    private boolean opened;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        if (online()) {
            open();
            return;
        }
        setContentView(R.layout.offline);
        findViewById(R.id.again).setOnClickListener(v -> {
            if (online()) open();
            else Toast.makeText(this, R.string.still_offline, Toast.LENGTH_SHORT).show();
        });
        waiting = new ConnectivityManager.NetworkCallback() {
            @Override
            public void onAvailable(Network network) {
                runOnUiThread(() -> { if (hasWindowFocus() && online()) open(); });
            }
        };
        manager().registerNetworkCallback(new NetworkRequest.Builder()
                .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET).build(), waiting);
    }

    /** Coming back from the phone's settings, where data or Wi-Fi was switched on. */
    @Override
    public void onWindowFocusChanged(boolean focus) {
        super.onWindowFocusChanged(focus);
        if (focus && waiting != null && online()) open();
    }

    @Override
    protected void onDestroy() {
        if (waiting != null) manager().unregisterNetworkCallback(waiting);
        super.onDestroy();
    }

    private ConnectivityManager manager() {
        return (ConnectivityManager) getSystemService(Context.CONNECTIVITY_SERVICE);
    }

    private boolean online() {
        NetworkCapabilities c = manager().getNetworkCapabilities(manager().getActiveNetwork());
        return c != null && c.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET);
    }

    private void open() {
        if (opened) return;
        opened = true;
        Intent go = new Intent(this, LauncherActivity.class);
        go.setData(getIntent().getData()); // a paangu.co.ke link that was tapped, or nothing
        go.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        startActivity(go);
        finish();
        overridePendingTransition(0, 0);
    }
}
