Name:       likeremote
Version:    1.5.3
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://github.com/liptech/likeremote
Vendor:     LIPTECH <likeremote@localhost>
Requires:   gtk3 libxcb libXfixes alsa-lib libva2 gstreamer1-plugins-base
Recommends: libayatana-appindicator-gtk3 libxdo

# https://docs.fedoraproject.org/en-US/packaging-guidelines/Scriptlets/

%description
The best open-source remote desktop client software, written in Rust.

%prep
# we have no source, so nothing here

%build
# we have no source, so nothing here

%global __python %{__python3}

%install
mkdir -p %{buildroot}/usr/bin/
mkdir -p %{buildroot}/usr/share/likeremote/
mkdir -p %{buildroot}/usr/share/likeremote/files/
mkdir -p %{buildroot}/usr/share/icons/hicolor/256x256/apps/
mkdir -p %{buildroot}/usr/share/icons/hicolor/scalable/apps/
install -m 755 $HBB/target/release/likeremote %{buildroot}/usr/bin/likeremote
install $HBB/libsciter-gtk.so %{buildroot}/usr/share/likeremote/libsciter-gtk.so
install $HBB/res/likeremote.service %{buildroot}/usr/share/likeremote/files/
install $HBB/res/128x128@2x.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/likeremote.png
install $HBB/res/scalable.svg %{buildroot}/usr/share/icons/hicolor/scalable/apps/likeremote.svg
install $HBB/res/likeremote.desktop %{buildroot}/usr/share/likeremote/files/
install $HBB/res/likeremote-link.desktop %{buildroot}/usr/share/likeremote/files/

%files
/usr/bin/likeremote
/usr/share/likeremote/libsciter-gtk.so
/usr/share/likeremote/files/likeremote.service
/usr/share/icons/hicolor/256x256/apps/likeremote.png
/usr/share/icons/hicolor/scalable/apps/likeremote.svg
/usr/share/likeremote/files/likeremote.desktop
/usr/share/likeremote/files/likeremote-link.desktop
/usr/share/likeremote/files/__pycache__/*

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
    rm /usr/share/applications/likeremote.desktop || true
    rm /usr/share/applications/likeremote-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
  ;;
esac
