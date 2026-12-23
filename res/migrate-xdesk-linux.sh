#!/bin/sh
set -e

is_old_xdesk_service() {
    grep -Eq '^ExecStart=(/usr/bin/xdesk|/usr/share/xdesk/xdesk)[[:blank:]]+--service([[:blank:]]|$)' "$1"
}

for unit in /etc/systemd/system/rustdesk.service /usr/lib/systemd/system/rustdesk.service; do
    if [ -f "$unit" ] && is_old_xdesk_service "$unit"; then
        # A higher-priority unit may belong to a real RustDesk installation.
        fragment=$(systemctl show --property=FragmentPath --value rustdesk.service)
        if [ -n "$fragment" ] && is_old_xdesk_service "$fragment"; then
            systemctl stop rustdesk.service
            systemctl disable rustdesk.service
        fi
        break
    fi
done

for unit in /etc/systemd/system/rustdesk.service /usr/lib/systemd/system/rustdesk.service; do
    if [ -f "$unit" ] && is_old_xdesk_service "$unit"; then
        rm -f "$unit"
    fi
done

for entry in /usr/share/applications/rustdesk.desktop /usr/share/applications/rustdesk-link.desktop; do
    if [ -f "$entry" ] && grep -qx 'Name=xDesk' "$entry" && grep -qx 'Exec=xdesk %u' "$entry"; then
        rm -f "$entry"
    fi
done
