KaitoOS Futuristic Edition - build kit
======================================

対象: Raspberry Pi 4 / ARM64 / Raspberry Pi OS (Debian Trixie) 系
デザイン: ダークネイビー + シアン/紫、Wayland labwc、Waybar、Wofi

今回追加した必須機能
--------------------
- ブラウザ: Chromium（KaitoOS Browserとしてアプリ一覧に登録）
- Wi-Fi: NetworkManager / wpa_supplicant / 無線LANファームウェア。Wi-Fi設定画面を用意
- マウス・キーボード: Linuxカーネルの標準入力サポートとlibinputを使用
  ※ Raspberry Pi 4の一般的なUSB/Bluetooth入力機器は標準サポート。機器固有の特殊ドライバは別途必要な場合があります。
- 設定 > 開発者情報: 「開発者：稲垣魁人」と表示

重要:
このZIPは完成済みの起動イメージ(.img.xz)ではなく、カスタマイズ用ソース一式です。
実際の.img.xzを作るには、Raspberry Pi公式pi-genでARM64イメージをビルドし、実機で起動・Wi-Fi・入力機器・ブラウザを検証する必要があります。

方法A: 既存のRaspberry Pi OS Desktopに適用
------------------------------------------------
1. Raspberry Pi 4でRaspberry Pi OS 64-bit Desktopを起動します。
2. ZIPをPiへコピーして展開します。
3. ターミナルで展開先へ移動し、次を実行します。
   sudo bash standalone/apply-kaitos.sh
4. 完了後に再起動します。

注意: Lite版ではなくDesktop版を使ってください。Lite版にはGUI環境がありません。

方法B: pi-genでカスタムイメージをビルド
------------------------------------------------
1. 64-bit Linuxビルド環境（またはWSL2 Ubuntu）を用意します。
2. Raspberry Pi公式pi-genのarm64ブランチを取得します。
   git clone --depth 1 --branch arm64 https://github.com/RPi-Distro/pi-gen.git
3. このZIPの pi-gen-stage4/02-kaitos を pi-gen/stage4/02-kaitos にコピーします。
4. pi-genのconfig.exampleを参考にconfigを作成し、IMG_NAME='KaitoOS'、RELEASE='trixie'、DEPLOY_COMPRESSION='xz' を設定します。
5. 公式READMEに従い依存関係を導入して build.sh を実行します。
6. 成功すると deploy/ に.img.xzが生成されます。

注意事項
--------
- Wi-Fi接続には地域・SSID・パスワードの設定が必要です。初回起動後にWi-Fi設定画面から接続してください。
- ChromiumはPi 4のメモリ容量によって動作が重くなる場合があります。
- マウスとキーボードは通常、別途ドライバのインストール不要です。libinputとカーネル標準ドライバで扱います。
- 以前の情報ではSDカードは約15GBです。Desktop + Chromiumのイメージは容量不足になる可能性があります。ビルド後の展開サイズを確認してください。
- SDカードへの書き込み時、カード内のデータは消去されます。
- ビルド成果物はSHA256と実機で検証してから使用してください。
