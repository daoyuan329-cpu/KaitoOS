#!/usr/bin/env python3
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
import subprocess

class Settings(Gtk.Window):
    def __init__(self):
        super().__init__(title="KaitoOS Settings")
        self.set_default_size(520, 360)
        self.set_border_width(22)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
        self.add(box)
        title = Gtk.Label()
        title.set_markup('<span size="xx-large" weight="bold" foreground="#65e6ff">KAITO OS</span>')
        box.pack_start(title, False, False, 4)
        subtitle = Gtk.Label(label="システム設定")
        box.pack_start(subtitle, False, False, 4)
        for label, command in [("Wi-Fi・ネットワーク設定", ["nm-connection-editor"]),
                               ("開発者情報", None)]:
            button = Gtk.Button(label=label)
            button.set_size_request(-1, 48)
            if command:
                button.connect("clicked", self.launch, command)
            else:
                button.connect("clicked", self.developer_info)
            box.pack_start(button, False, False, 2)
        box.pack_end(Gtk.Label(label="KaitoOS Futuristic Edition"), False, False, 4)
    def launch(self, _button, command):
        try: subprocess.Popen(command)
        except Exception as e: self.message(str(e))
    def developer_info(self, _button):
        dialog = Gtk.MessageDialog(transient_for=self, flags=0,
            message_type=Gtk.MessageType.INFO, buttons=Gtk.ButtonsType.CLOSE,
            text="開発者情報")
        dialog.format_secondary_text("開発者：稲垣魁人\nOS：KaitoOS Futuristic Edition")
        dialog.run(); dialog.destroy()
    def message(self, text):
        d = Gtk.MessageDialog(transient_for=self, flags=0, message_type=Gtk.MessageType.ERROR,
                              buttons=Gtk.ButtonsType.CLOSE, text=text)
        d.run(); d.destroy()

win = Settings()
win.connect("destroy", Gtk.main_quit)
win.show_all()
Gtk.main()
