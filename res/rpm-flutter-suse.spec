Name:       likeremote
Version:    1.5.3
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://github.com/liptech/likeremote
Vendor:     LIPTECH <likeremote@localhost>
Requires:   gtk3 libxcb1 libXfixes3 alsa-utils libXtst6 libva2 gstreamer-plugins-base gstreamer-plugin-pipewire
Recommends: libayatana-appindicator3-1 xdotool libdrm.so.2()(64bit) libEGL.so.1()(64bit) libGLESv2.so.2()(64bit)
Provides:   libdesktop_drop_plugin.so()(64bit), libdesktop_multi_window_plugin.so()(64bit), libfile_selector_linux_plugin.so()(64bit), libflutter_custom_cursor_plugin.so()(64bit), libflutter_linux_gtk.so()(64bit), libscreen_retriever_plugin.so()(64bit), libtray_manager_plugin.so()(64bit), liburl_launcher_linux_plugin.so()(64bit), libwindow_manager_plugin.so()(64bit), libwindow_size_plugin.so()(64bit), libtexture_rgba_renderer_plugin.so()(64bit)
# libdrmtap is dlopen-ed by the root service only when DRM capture is on, and falls back if it cannot
# load, so its own dependencies (newer glibc, EGL, libdrm) must not become requirements of the package.
%global __requires_exclude_from ^/usr/lib/likeremote/.*$
%global __provides_exclude_from ^/usr/lib/likeremote/.*$

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

# %global __python %{__python3}

%install

mkdir -p "%{buildroot}/usr/share/likeremote" && cp -r ${HBB}/flutter/build/linux/x64/release/bundle/* -t "%{buildroot}/usr/share/likeremote"
mkdir -p "%{buildroot}/usr/bin"
install -Dm 644 $HBB/res/likeremote.service -t "%{buildroot}/usr/share/likeremote/files"
install -Dm 644 $HBB/res/likeremote.desktop -t "%{buildroot}/usr/share/likeremote/files"
install -Dm 644 $HBB/res/likeremote-link.desktop -t "%{buildroot}/usr/share/likeremote/files"
install -Dm 644 $HBB/res/128x128@2x.png "%{buildroot}/usr/share/icons/hicolor/256x256/apps/likeremote.png"
install -Dm 644 $HBB/res/scalable.svg "%{buildroot}/usr/share/icons/hicolor/scalable/apps/likeremote.svg"
mkdir -p "%{buildroot}/usr/lib/likeremote"
so=$(find "${DRMTAP_PREBUILT_DIR:-${HBB}/third_party/libdrmtap/build-pkg}" -maxdepth 1 -type f -name 'libdrmtap.so.0.*' 2>/dev/null || true)
if [ -n "$so" ]; then install -Dm 755 "$so" -t "%{buildroot}/usr/lib/likeremote"; ln -s "$(basename "$so")" "%{buildroot}/usr/lib/likeremote/libdrmtap.so.0"; fi

%files
/usr/share/likeremote/*
/usr/lib/likeremote
/usr/share/likeremote/files/likeremote.service
/usr/share/icons/hicolor/256x256/apps/likeremote.png
/usr/share/icons/hicolor/scalable/apps/likeremote.svg
/usr/share/likeremote/files/likeremote.desktop
/usr/share/likeremote/files/likeremote-link.desktop

%changelog
# let's skip this for now

%pre
# can do something for centos7
case "$1" in
  1)
    # for install
  ;;
  2)
    # for upgrade
    systemctl stop likeremote || true
  ;;
esac

%post
cp /usr/share/likeremote/files/likeremote.service /etc/systemd/system/likeremote.service
cp /usr/share/likeremote/files/likeremote.desktop /usr/share/applications/
cp /usr/share/likeremote/files/likeremote-link.desktop /usr/share/applications/
ln -sf /usr/share/likeremote/likeremote /usr/bin/likeremote
systemctl daemon-reload
systemctl enable likeremote
systemctl start likeremote
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop likeremote || true
    systemctl disable likeremote || true
    rm /etc/systemd/system/likeremote.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/bin/likeremote || true
    rmdir /usr/lib/likeremote || true
    rmdir /usr/local/likeremote || true
    rmdir /usr/share/likeremote || true
    rm /usr/share/applications/likeremote.desktop || true
    rm /usr/share/applications/likeremote-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
    rmdir /usr/lib/likeremote || true
    rmdir /usr/local/likeremote || true
  ;;
esac
