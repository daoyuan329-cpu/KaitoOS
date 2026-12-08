#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo '管理者権限で実行してください: sudo bash apply-kaitos.sh' >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo 'このスクリプトはDebian/Raspberry Pi OS系でのみ利用できます。' >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  labwc waybar wofi foot swaybg mako-notifier \
  papirus-icon-theme fonts-inter fonts-jetbrains-mono \
  xwayland pcmanfm chromium network-manager network-manager-gnome \
  wpasupplicant wireless-regdb firmware-brcm80211 libinput10 \
  xserver-xorg-input-libinput python3 python3-gi python3-gi-cairo gir1.2-gtk-3.0

install -d -m 0755 /usr/share/kaitos

# KaitoOS browser and settings launchers.
install -d -m 0755 /usr/share/applications /usr/share/kaitos
cat > /usr/share/applications/kaitos-browser.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=KaitoOS Browser
Comment=Browse the web with Chromium
Exec=chromium %U
Icon=chromium
Categories=Network;WebBrowser;
Terminal=false
StartupNotify=true
DESKTOP
cat > /usr/share/applications/kaitos-settings.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=KaitoOS Settings
Comment=KaitoOS system settings and developer information
Exec=python3 /usr/share/kaitos/kaitos-settings.py
Icon=preferences-system
Categories=Settings;System;
Terminal=false
DESKTOP
cat > /usr/share/kaitos/kaitos-settings.py <<'PYAPP'
#!/usr/bin/env python3
import gi, subprocess
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
class Settings(Gtk.Window):
 def __init__(self):
  super().__init__(title="KaitoOS Settings"); self.set_default_size(520,360); self.set_border_width(22)
  box=Gtk.Box(orientation=Gtk.Orientation.VERTICAL,spacing=14); self.add(box)
  title=Gtk.Label(); title.set_markup('<span size="xx-large" weight="bold" foreground="#65e6ff">KAITO OS</span>'); box.pack_start(title,False,False,4)
  box.pack_start(Gtk.Label(label="システム設定"),False,False,4)
  for label,cmd in [("Wi-Fi・ネットワーク設定",["nm-connection-editor"]),("開発者情報",None)]:
   b=Gtk.Button(label=label); b.set_size_request(-1,48); b.connect("clicked", self.info if cmd is None else self.launch, cmd) if cmd is not None else b.connect("clicked",self.info); box.pack_start(b,False,False,2)
  box.pack_end(Gtk.Label(label="KaitoOS Futuristic Edition"),False,False,4)
 def launch(self,b,cmd): subprocess.Popen(cmd)
 def info(self,b):
  d=Gtk.MessageDialog(transient_for=self,flags=0,message_type=Gtk.MessageType.INFO,buttons=Gtk.ButtonsType.CLOSE,text="開発者情報"); d.format_secondary_text("開発者：稲垣魁人\nOS：KaitoOS Futuristic Edition"); d.run(); d.destroy()
w=Settings(); w.connect("destroy",Gtk.main_quit); w.show_all(); Gtk.main()
PYAPP
chmod 0644 /usr/share/kaitos/kaitos-settings.py
# NetworkManager handles Wi-Fi; keyboard and mouse input are provided by Linux kernel + libinput.
systemctl enable NetworkManager.service || true
cat > /usr/share/kaitos/README.txt <<'TXT'
KaitoOS Futuristic Edition theme files are installed under /etc/skel/.config
and copied to existing home directories by apply-kaitos.sh.
TXT

install -d -m 0755 /etc/skel/.config/labwc /etc/skel/.config/waybar /etc/skel/.config/wofi
cat > /etc/skel/.config/labwc/rc.xml <<'XML'
<?xml version="1.0"?>
<labwc_config>
  <keyboard>
    <keybind key="W-d"><action name="Execute" command="wofi --show drun"/></keybind>
    <keybind key="W-Return"><action name="Execute" command="foot"/></keybind>
    <keybind key="W-e"><action name="Execute" command="pcmanfm"/></keybind>
  </keyboard>
  <theme>
    <name>Adwaita-dark</name>
  </theme>
</labwc_config>
XML

cat > /etc/skel/.config/labwc/autostart <<'EOF2'
#!/bin/sh
swaybg -c '#070b1e' >/dev/null 2>&1 &
waybar >/dev/null 2>&1 &
mako >/dev/null 2>&1 &
nm-applet --indicator >/dev/null 2>&1 &
EOF2
chmod 0755 /etc/skel/.config/labwc/autostart

cat > /etc/skel/.config/waybar/config <<'JSON'
{
  "layer": "top",
  "position": "top",
  "height": 36,
  "spacing": 8,
  "modules-left": ["custom/brand", "wlr/workspaces"],
  "modules-center": ["clock"],
  "modules-right": ["pulseaudio", "network", "cpu", "memory", "tray"],
  "custom/brand": {"format": "◆  KAITO OS", "tooltip": false},
  "wlr/workspaces": {"format": "{name}", "on-click": "activate"},
  "clock": {"format": "󰥔  {:%Y-%m-%d  %H:%M}", "tooltip": false},
  "pulseaudio": {"format": "VOL {volume}%", "format-muted": "MUTED", "on-click": "pavucontrol"},
  "network": {"format-wifi": "WIFI {essid}", "format-ethernet": "LAN", "format-disconnected": "OFFLINE"},
  "cpu": {"format": "CPU {usage}%"},
  "memory": {"format": "RAM {percentage}%"},
  "tray": {"spacing": 8}
}
JSON

cat > /etc/skel/.config/waybar/style.css <<'CSS'
* {
  font-family: "Inter", "JetBrains Mono", sans-serif;
  font-size: 11px;
  min-height: 0;
}
window#waybar {
  background: rgba(8, 13, 35, 0.90);
  color: #e8f3ff;
  border-bottom: 1px solid rgba(69, 210, 255, 0.55);
}
#custom-brand { color: #65e6ff; font-weight: 800; padding: 0 14px; }
#workspaces button { color: #9eafd0; padding: 0 9px; border-radius: 8px; }
#workspaces button.active { color: #07111f; background: #62dcff; }
#clock, #pulseaudio, #network, #cpu, #memory, #tray {
  padding: 0 10px;
  margin: 5px 2px;
  border-radius: 8px;
  background: rgba(67, 91, 145, 0.28);
}
#clock { color: #c9b7ff; }
CSS

cat > /etc/skel/.config/wofi/style.css <<'CSS'
window { background-color: rgba(8, 13, 35, 0.97); border: 1px solid #56dfff; border-radius: 14px; }
#input { margin: 10px; color: #eaf7ff; background: #151f40; border: 1px solid #536a9c; border-radius: 8px; }
#inner-box { margin: 8px; }
#entry { padding: 8px; color: #eaf7ff; border-radius: 8px; }
#entry:selected { background: #164e70; }
#text { margin: 3px; }
CSS

# Apply defaults to existing non-system home directories without overwriting user files.
while IFS=: read -r username _ uid _ _ home shell; do
  if [[ "$uid" -ge 1000 && "$uid" -lt 60000 && -d "$home" && "$home" != "/nonexistent" ]]; then
    install -d -o "$username" -g "$username" "$home/.config"
    for item in labwc waybar wofi; do
      if [[ ! -e "$home/.config/$item" ]]; then
        cp -a "/etc/skel/.config/$item" "$home/.config/"
        chown -R "$username:$username" "$home/.config/$item"
      fi
    done
  fi
done < /etc/passwd

echo
 echo 'KaitoOSテーマを適用しました。再起動してください: sudo reboot'
