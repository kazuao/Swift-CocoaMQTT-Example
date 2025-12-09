# MQTT Implementation Plan

## Goals
- Load broker settings from `Config.plist` (host, port, clientId, topic base).
- Implement two demo flows: `push` (publish) and `echo` (receive and show updates), under the base topic.
- Connect via button, publish via button, and subscribe to receive automatically.

## Proposed Steps
- Config handling: create a loader to read `Config.plist` into `BrokerConfig`; validate host/port/topic and auto-generate `clientId` if空.
- MQTT service: wrap CocoaMQTT for connect/disconnect, subscribe, publish, delegate callbacks; QoS1 default, retain=false, auto-reconnect ON (2s min backoff).
- Connection UX: connect/disconnectボタンを`ContentView`→`MQTTViewModel`経由で制御し、状態/エラー表示。
- Publishing UX: 入力欄＋送信ボタンで `push` へpublish（JSON/プレーンを選択可、JSONは`message` + `timestamp`）。未接続時は無効化。
- Subscription UX: 接続時に `echo` を自動subscribeし、受信をリストに時刻付きで表示。
- Logging/metrics: CocoaMQTTのデバッグログを有効化。必要に応じて詳細ログの切替を検討。

## Decisions (answered)
- トピック: baseトピック（`Config.plist`の`topic`）があれば `<base>/push` / `<base>/echo`、空ならイベント名のみ。
- ペイロード: デフォルトJSON `{ "message": "...", "timestamp": "<ISO8601>" }`。プレーンテキスト送信も選択可。
- 認証/TLS: 認証なし、TLSなし（デモ用途）。
- QoS/retain: QoS1、retainはOFF。
- 再接続: 有効。CocoaMQTTのautoReconnectを使用（最小2秒）。

## Progress
- [x] 設計/方針を反映した`MQTTService`実装（接続・自動再接続・publish/subscribe・JSON生成）。
- [x] `MQTTViewModel`で状態管理とUIバインド、受信ログ保持。
- [x] `ContentView`で接続/切断ボタン、`push`送信UI、`echo`受信リストを追加。
- [ ] 実機/シミュレータでの接続テスト（ブローカー設定入力後に実施）。
