# Swift-CocoaMQTT-Example

SwiftUI から CocoaMQTT を使って MQTT ブローカーに接続し、`push` へ送信・`echo` を購読するサンプルです。  
Swift のクライアントサイド視点での MQTT の概要、設定項目、CocoaMQTT の使い方を整理しています。

## MQTT をクライアント側から見たポイント
- **接続の流れ**: TCP 接続後に `CONNECT` を送信し、ブローカーから `CONNACK` が返ると接続完了。
- **キープアライブ**: `keepAlive` 間隔で `PINGREQ/PINGRESP` を行い、接続維持を確認。
- **Publish/Subscribe**: クライアントはトピックに対して publish/subscribe を行う。階層は `/` 区切りで管理。
- **QoS**: 配送保証レベル。`0` (at most once)、`1` (at least once)、`2` (exactly once)。
- **セッション**: `cleanSession` を `true` にすると、切断時にサブスク情報や未配信メッセージを保持しない。
- **Retained**: `retained` を `true` にすると、ブローカーが最新メッセージを保持して再接続時に配布。

## このアプリの通信仕様
- `Config.plist` の `topic` をベースに `topic/push` へ送信、`topic/echo` を購読。
- publish/subscribe は `QoS1`、`retained=false`。
- `keepAlive=60`、`autoReconnect=true`、再接続間隔は 2 秒。
- `cleanSession=true`、`enableSSL=false`（TLS は未使用）。
- ペイロードは `JSON` または `プレーン` の切り替えに対応（JSON では `message` と `timestamp` を送信）。

## 設定 (Config.plist)
`Example CocoaMQTT/Config.plist` でブローカー接続情報を指定します。

```xml
<dict>
  <key>host</key>
  <string>YOUR_BROKER_HOST</string>
  <key>port</key>
  <string>1883</string>
  <key>clientId</key>
  <string>demo-mqtt-client</string>
  <key>topic</key>
  <string>demo</string>
</dict>
```

- **host**: ブローカーのホスト名または IP
- **port**: MQTT ポート (通常 1883 / TLS なら 8883)
- **clientId**: クライアント識別子 (空なら自動生成)
- **topic**: トピックのベース名 (例: `demo` → `demo/push`, `demo/echo`)

注意: 実運用のホスト名や認証情報はコミットしないでください。`Config.plist` はテンプレートとして扱い、ローカルや CI の安全な設定に移すことを推奨します。

## CocoaMQTT について
- **CocoaMQTT** は Swift 製の MQTT クライアントライブラリです。
- `CocoaMQTTDelegate` を通じて接続状態やメッセージ受信を扱います。
- 本サンプルでは `MQTTService` で接続/送信/購読を集約し、`MQTTViewModel` が UI と状態連携しています。
- 依存関係は Swift Package Manager 経由で解決されます。

## 実行
1. `Example CocoaMQTT/Config.plist` にブローカー設定を反映
2. Xcode でプロジェクトを開く

```sh
open "Example CocoaMQTT.xcodeproj"
```

CLI ビルド例 (iOS Simulator):

```sh
xcodebuild -project "Example CocoaMQTT.xcodeproj" -scheme "Example CocoaMQTT" -destination 'platform=iOS Simulator,name=iPhone 15' build
```
