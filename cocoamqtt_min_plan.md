# CocoaMQTT 簡易確認メモ

## 受信の単体テスト
- 監視: `mosquitto_sub -h 192.168.50.106 -p 1883 -t 'demo/#' -v`
- アプリ購読テスト: `mosquitto_pub -h 192.168.50.106 -p 1883 -t 'demo/echo' -m 'test-echo'`
  - これでアプリに表示されれば購読は問題なし。`demo/push`→`demo/echo` に流す処理が無いだけ。

## 一時的エコー（簡易ブリッジ）
- ホスト側で `demo/push` を受けて `demo/echo` に流す例:
  ```bash
  mosquitto_sub -h 192.168.50.106 -p 1883 -t 'demo/push' -v | while read -r line; do
    payload="${line#* }"  # "topic payload" 形式の後ろを抜き出す
    mosquitto_pub -h 192.168.50.106 -p 1883 -t 'demo/echo' -m "$payload"
  done
  ```
- これでアプリの受信リストに出れば、恒久的にはブローカー側で同等のルールを設定すればよい。

## 追加の確認ポイント
- `mosquitto_sub -h 192.168.50.106 -p 1883 -t 'demo/#' -v` でアプリの publish (`demo/push`) が見えているかを随時確認。
- UI側ログ: `[MQTTService] subscribe -> demo/echo` と `recv <- demo/echo: ...` が出るかをXcodeコンソールで見る。
