//
//  MQTTService.swift
//  Example CocoaMQTT
//
//  Created by kazunori.aoki on 2025/12/09.
//

import Foundation
import CocoaMQTT

struct BrokerConfig {
    let host: String
    let port: UInt16
    let clientId: String
    let topicBase: String

    enum Error: Swift.Error {
        case missingPlist
        case invalidField(String)
    }

    static func load() throws -> BrokerConfig {
        guard let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path) as? [String: Any] else {
            throw Error.missingPlist
        }

        guard let host = (dict["host"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !host.isEmpty else {
            throw Error.invalidField("host")
        }

        let topicBase = (dict["topic"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let rawPort = (dict["port"] as? String) ?? "1883"
        guard let port = UInt16(rawPort) else {
            throw Error.invalidField("port")
        }

        let providedClientId = (dict["clientId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let clientId = providedClientId.isEmpty ? "ExampleMQTT-\(UUID().uuidString.prefix(8))" : providedClientId

        return BrokerConfig(host: host, port: port, clientId: clientId, topicBase: topicBase)
    }
}

enum ConnectionState: Equatable {
    case disconnected
    case connecting
    case connected
    case error(String)
}

final class MQTTService: NSObject {
    var onMessage: ((String, String) -> Void)?
    var onStateChange: ((ConnectionState) -> Void)?

    private var mqtt: CocoaMQTT?
    private var config: BrokerConfig?
    private let reconnectMin: TimeInterval = 2
    private var didSubscribeEcho = false

    func connect(with config: BrokerConfig) {
        self.config = config
        mqtt?.disconnect()

        let client = CocoaMQTT(clientID: config.clientId, host: config.host, port: config.port)
        client.keepAlive = 60
        client.autoReconnect = true
        client.autoReconnectTimeInterval = UInt16(reconnectMin)
        client.delegate = self
        client.logLevel = .debug
        client.enableSSL = false
        client.cleanSession = true

        mqtt = client
        notifyState(.connecting)
        _ = client.connect()
    }

    func disconnect() {
        mqtt?.disconnect()
    }

    func publishPush(message: String, asJSON: Bool) {
        guard let mqtt, mqtt.connState == .connected, let config else { return }
        let targetTopic = topic(for: "push", base: config.topicBase)

        let payloadString: String
        if asJSON {
            let payload: [String: Any] = [
                "message": message,
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ]
            guard let data = try? JSONSerialization.data(withJSONObject: payload),
                  let json = String(data: data, encoding: .utf8) else { return }
            payloadString = json
        } else {
            payloadString = message
        }

        log("as json \(asJSON)")
        log("publish -> \(targetTopic): \(payloadString)")
        mqtt.publish(targetTopic, withString: payloadString, qos: .qos1, retained: false)
    }

    private func subscribeToEcho() {
        guard let mqtt, let config, !didSubscribeEcho else { return }
        let echoTopic = topic(for: "echo", base: config.topicBase)
        log("subscribe -> \(echoTopic)")
        mqtt.subscribe(echoTopic, qos: .qos1)
        didSubscribeEcho = true
    }

    private func topic(for event: String, base: String) -> String {
        let trimmedBase = base.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !trimmedBase.isEmpty else { return event }
        return "\(trimmedBase)/\(event)"
    }

    private func notifyState(_ state: ConnectionState) {
        DispatchQueue.main.async { [weak self] in
            guard self != nil else { return }
            self?.onStateChange?(state)
        }
    }

    private func notifyMessage(topic: String, payload: String) {
        DispatchQueue.main.async { [weak self] in
            guard self != nil else { return }
            self?.onMessage?(topic, payload)
        }
    }

    private func log(_ message: String) {
        print("[MQTTService] \(message)")
    }
}

extension MQTTService: CocoaMQTTDelegate {
    func mqtt(_ mqtt: CocoaMQTT, didStateChangeTo state: CocoaMQTTConnState) {
        switch state {
        case .connected:
            notifyState(.connected)
            subscribeToEcho()
        case .connecting:
            notifyState(.connecting)
        case .disconnected:
            notifyState(.disconnected)
        default:
            break
        }
    }

    func mqtt(_ mqtt: CocoaMQTT, didReceiveMessage message: CocoaMQTTMessage, id: UInt16) {
        let payload = message.string ?? ""
        log("recv <- \(message.topic): \(payload)")
        notifyMessage(topic: message.topic, payload: payload)
    }

    func mqtt(_ mqtt: CocoaMQTT, didConnectAck ack: CocoaMQTTConnAck) {
        if ack == .accept {
            notifyState(.connected)
            subscribeToEcho()
        } else {
            notifyState(.error("Connect failed: \(ack)"))
        }
    }

    func mqttDidDisconnect(_ mqtt: CocoaMQTT, withError err: Error?) {
        didSubscribeEcho = false
        if let err {
            notifyState(.error(err.localizedDescription))
        } else {
            notifyState(.disconnected)
        }
    }

    func mqtt(_ mqtt: CocoaMQTT, didConnect host: String, port: Int) { }

    func mqtt(_ mqtt: CocoaMQTT, didPublishMessage message: CocoaMQTTMessage, id: UInt16) {
        log("publish acked id=\(id) topic=\(message.topic)")
    }

    func mqtt(_ mqtt: CocoaMQTT, didPublishAck id: UInt16) {
        log("publish QoS1 ack id=\(id)")
    }

    func mqtt(_ mqtt: CocoaMQTT, didSubscribeTopics success: NSDictionary, failed: [String]) {
        log("subscribed success=\(success.allKeys)")
        if !failed.isEmpty { log("subscribe failed: \(failed)") }
    }

    func mqtt(_ mqtt: CocoaMQTT, didUnsubscribeTopics topics: [String]) {
        log("unsubscribed: \(topics)")
    }

    func mqttDidPing(_ mqtt: CocoaMQTT) { }

    func mqttDidReceivePong(_ mqtt: CocoaMQTT) { }

    func mqtt(_ mqtt: CocoaMQTT, didReceive trust: SecTrust, completionHandler: @escaping (Bool) -> Void) {
        completionHandler(true)
    }

    func mqtt(_ mqtt: CocoaMQTT, didPublishComplete id: UInt16) { }

    func mqtt(_ mqtt: CocoaMQTT, didReceiveStreamMessage message: CocoaMQTTMessage, id: UInt16) { }
}
