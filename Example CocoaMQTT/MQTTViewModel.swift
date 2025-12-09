//
//  MQTTViewModel.swift
//  Example CocoaMQTT
//
//  Created by kazunori.aoki on 2025/12/09.
//

import Foundation
import Combine

enum PayloadFormat: String, CaseIterable, Identifiable {
    case json
    case plain

    var id: String { rawValue }
    var label: String { rawValue.uppercased() }
}

struct ReceivedMessage: Identifiable {
    let id = UUID()
    let topic: String
    let payload: String
    let receivedAt: Date
}

@MainActor
final class MQTTViewModel: ObservableObject {
    @Published var connectionState: ConnectionState = .disconnected
    @Published var statusText: String = "Disconnected"
    @Published var outgoingMessage: String = ""
    @Published var receivedMessages: [ReceivedMessage] = []
    @Published var lastError: String?
    @Published var payloadFormat: PayloadFormat = .json

    private let service: MQTTService = .init()
    private var config: BrokerConfig?
    private var cancellables = Set<AnyCancellable>()

    init() {
        bindService()
        loadConfig()
    }

    func connect() {
        guard let config else {
            lastError = "Config.plist が読み込めませんでした"
            return
        }
        service.connect(with: config)
    }

    func disconnect() {
        service.disconnect()
    }

    func publishDemoPush() {
        service.publishPush(message: outgoingMessage, asJSON: payloadFormat == .json)
    }

    var isConnected: Bool {
        if case .connected = connectionState { return true }
        return false
    }

    private func bindService() {
        service.onStateChange = { [weak self] state in
            self?.connectionState = state
            switch state {
            case .connected:
                self?.statusText = "接続済み"
                self?.lastError = nil
            case .connecting:
                self?.statusText = "接続中..."
            case .disconnected:
                self?.statusText = "未接続"
            case .error(let message):
                self?.statusText = "エラー: \(message)"
                self?.lastError = message
            }
        }

        service.onMessage = { [weak self] topic, payload in
            let item = ReceivedMessage(topic: topic, payload: payload, receivedAt: Date())
            self?.receivedMessages.insert(item, at: 0)
        }
    }

    private func loadConfig() {
        Task { [weak self] in
            guard let self else { return }
            do {
                let config = try await service.load()
                self.config = config
            } catch {
                self.lastError = "Config.plist の読み込みに失敗しました: \(error)"
                self.statusText = "設定エラー"
            }
        }
    }
}
