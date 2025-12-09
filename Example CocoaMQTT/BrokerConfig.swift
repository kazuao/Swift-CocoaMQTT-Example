//
//  BrokerConfig.swift
//  Example CocoaMQTT
//
//  Created by kazunori.aoki on 2025/12/09.
//

import Foundation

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
