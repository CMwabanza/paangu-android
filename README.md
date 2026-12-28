# Paangu for Android

Opens https://paangu.co.ke full screen on an Android phone (Android 7 and newer), with its own icon and alerts.
Paangu itself is not in this app, so Paangu updates reach every phone at once. There are no keys or customer data here.

To release a new version: raise `version.txt`, commit and push. GitHub builds and signs `Paangu.apk`, opens it on a test phone and, if it does not crash, puts it in Releases.
The signing key lives only in this repo's secret boxes and in the owner's private folder.
