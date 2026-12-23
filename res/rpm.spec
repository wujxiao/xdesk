Name:       xdesk
Version:    1.5.5
Release:    0
Summary:    RPM package
License:    GPL-3.0
URL:        https://rustdesk.com
Vendor:     rustdesk <info@rustdesk.com>
Conflicts:  rustdesk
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
mkdir -p %{buildroot}/usr/share/rustdesk/
mkdir -p %{buildroot}/usr/share/rustdesk/files/
mkdir -p %{buildroot}/usr/share/icons/hicolor/256x256/apps/
install -m 755 $HBB/target/release/xdesk %{buildroot}/usr/bin/xdesk
install $HBB/libsciter-gtk.so %{buildroot}/usr/share/rustdesk/libsciter-gtk.so
install $HBB/res/migrate-xdesk-linux.sh %{buildroot}/usr/share/rustdesk/files/
install $HBB/res/xdesk.service %{buildroot}/usr/share/rustdesk/files/
install $HBB/res/128x128@2x.png %{buildroot}/usr/share/icons/hicolor/256x256/apps/xdesk.png
install $HBB/res/xdesk.desktop %{buildroot}/usr/share/rustdesk/files/
install $HBB/res/xdesk-link.desktop %{buildroot}/usr/share/rustdesk/files/

%files
/usr/bin/xdesk
/usr/share/rustdesk/libsciter-gtk.so
/usr/share/rustdesk/files/migrate-xdesk-linux.sh
/usr/share/rustdesk/files/xdesk.service
/usr/share/icons/hicolor/256x256/apps/xdesk.png
/usr/share/rustdesk/files/xdesk.desktop
/usr/share/rustdesk/files/xdesk-link.desktop
/usr/share/rustdesk/files/__pycache__/*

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
    systemctl stop xdesk.service || true
  ;;
esac

%post
sh /usr/share/rustdesk/files/migrate-xdesk-linux.sh || exit $?
cp /usr/share/rustdesk/files/xdesk.service /etc/systemd/system/xdesk.service
cp /usr/share/rustdesk/files/xdesk.desktop /usr/share/applications/
cp /usr/share/rustdesk/files/xdesk-link.desktop /usr/share/applications/
systemctl daemon-reload
systemctl enable xdesk.service
systemctl start xdesk.service
update-desktop-database

%preun
case "$1" in
  0)
    # for uninstall
    systemctl stop xdesk.service || true
    systemctl disable xdesk.service || true
    rm /etc/systemd/system/xdesk.service || true
  ;;
  1)
    # for upgrade
  ;;
esac

%postun
case "$1" in
  0)
    # for uninstall
    rm /usr/share/applications/xdesk.desktop || true
    rm /usr/share/applications/xdesk-link.desktop || true
    update-desktop-database
  ;;
  1)
    # for upgrade
  ;;
esac
