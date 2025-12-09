//
//  ContentView.swift
//  Example CocoaMQTT
//
//  Created by kazunori.aoki on 2025/12/09.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MQTTViewModel()

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                statusRow

                VStack(alignment: .leading, spacing: 8) {
                    Text("push に送るメッセージ (JSON/プレーン)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField("メッセージ", text: $viewModel.outgoingMessage, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)

                    Picker("ペイロード形式", selection: $viewModel.payloadFormat) {
                        ForEach(PayloadFormat.allCases) { format in
                            Text(format == .json ? "JSON" : "プレーン")
                                .tag(format)
                        }
                    }
                    .pickerStyle(.segmented)

                    Button {
                        viewModel.publishDemoPush()
                    } label: {
                        Label("push に送信", systemImage: "paperplane.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.isConnected || viewModel.outgoingMessage.isEmpty)
                }

                if let error = viewModel.lastError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Text("echo 受信")
                    .font(.headline)

                List(viewModel.receivedMessages) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.topic)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(item.receivedAt, style: .time)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Text(item.payload)
                            .font(.body)
                            .lineLimit(nil)
                    }
                }
                .listStyle(.inset)
            }
            .padding()
            .navigationTitle("MQTT Demo")
        }
    }

    private var statusRow: some View {
        HStack {
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
            Text(viewModel.statusText)
                .font(.subheadline)
            Spacer()
            Button {
                if viewModel.isConnected {
                    viewModel.disconnect()
                } else {
                    viewModel.connect()
                }
            } label: {
                Label(viewModel.isConnected ? "切断" : "接続", systemImage: viewModel.isConnected ? "wifi.slash" : "antenna.radiowaves.left.and.right")
            }
            .buttonStyle(.bordered)
        }
    }

    private var statusColor: Color {
        switch viewModel.connectionState {
        case .connected:
            return .green
        case .connecting:
            return .yellow
        case .error:
            return .red
        case .disconnected:
            return .gray
        }
    }
}

#Preview {
    ContentView()
}
