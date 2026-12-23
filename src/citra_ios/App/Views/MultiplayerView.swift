// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

import AzaharCore
import SwiftUI

/// Joins, hosts and shows a multiplayer room. Games with local wireless play over the room.
struct MultiplayerView: View {
    @EnvironmentObject private var multiplayer: MultiplayerSession
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if multiplayer.isInRoom {
                    RoomView()
                } else {
                    ConnectView()
                }
            }
            .navigationTitle("Multiplayer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private enum ConnectMode: String, CaseIterable, Identifiable {
    case browse = "Browse"
    case join = "Join"
    case host = "Host"
    var id: String { rawValue }
}

private struct ConnectView: View {
    @EnvironmentObject private var multiplayer: MultiplayerSession

    @AppStorage("multiplayer.address") private var address = ""
    @AppStorage("multiplayer.port") private var port = "24872"
    @AppStorage("multiplayer.nickname") private var nickname = ""
    @AppStorage("multiplayer.roomName") private var roomName = "Neroli Room"
    @AppStorage("multiplayer.maxMembers") private var maxMembers = 4
    @AppStorage("multiplayer.directory") private var directory = ""
    @State private var password = ""
    @State private var mode = ConnectMode.browse
    @State private var rooms: [PublicRoom]?
    @State private var directoryError: String?
    @State private var isLoadingRooms = false

    private var portNumber: Int { Int(port) ?? 0 }
    private var trimmedAddress: String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        Form {
            Section {
                Picker("Mode", selection: $mode) {
                    ForEach(ConnectMode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
            } footer: {
                if mode == .browse {
                    Text("Browse a public room directory and select a room to join.")
                } else if mode == .join {
                    Text("Enter the address and UDP port of a room, including a room hosted on "
                         + "another network.")
                } else {
                    Text("This creates a private room. To host over the internet, forward this "
                         + "UDP port on your router to this device and share your public IPv4 "
                         + "address and port with the players.")
                }
            }

            Section("You") {
                TextField("Nickname", text: $nickname)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !nickname.isEmpty && !AZMultiplayer.isValidNickname(nickname) {
                    Text("4 to 20 letters, digits, spaces or . _ -")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            if mode == .browse {
                publicRooms
            } else {
                roomFields
                connectButton
            }
        }
        .onAppear {
            if nickname.isEmpty { nickname = multiplayer.suggestedNickname }
        }
        .onChange(of: directory) { _ in
            rooms = nil
            directoryError = nil
        }
    }

    private var roomFields: some View {
        Section("Room") {
            if mode == .join {
                TextField("IPv4 address or host name", text: $address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                TextField("Room Name", text: $roomName)
                Stepper("Players: \(maxMembers)", value: $maxMembers, in: 2...16)
            }
            TextField("Port", text: $port)
                .keyboardType(.numberPad)
            SecureField("Password (if required)", text: $password)
        }
    }

    private var connectButton: some View {
        Section {
            Button {
                connect()
            } label: {
                HStack {
                    Text(mode == .join ? "Join Room" : "Create Room")
                    if multiplayer.isWorking {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(!canConnect || multiplayer.isWorking)
            if let error = multiplayer.errorMessage {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
            }
        } footer: {
            Text("Start the game before joining. Players in a room can use the game's local "
                 + "wireless mode. Local network access may be needed in iOS Settings. "
                 + "Internet hosting needs a reachable public address; some networks and "
                 + "cellular connections cannot forward ports.")
        }
    }

    private var publicRooms: some View {
        Group {
            Section {
                TextField("https://directory.example", text: $directory)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button(isLoadingRooms ? "Loading…" : "Refresh Rooms", action: loadRooms)
                    .disabled(isLoadingRooms)
                if let directoryError {
                    Text(directoryError).font(.callout).foregroundStyle(.red)
                }
            } header: {
                Text("Room Directory")
            } footer: {
                Text("Enter the HTTPS address of a Citra-compatible room directory.")
            }

            if let rooms {
                Section("Public Rooms") {
                    if rooms.isEmpty {
                        Text("No public rooms were returned.").foregroundStyle(.secondary)
                    }
                    ForEach(Array(rooms.enumerated()), id: \.offset) { _, room in
                        let compatible = room.netVersion == Int(AZMultiplayer.networkVersion)
                        Button {
                            address = room.address
                            port = String(room.port)
                            password = ""
                            mode = .join
                        } label: {
                            VStack(alignment: .leading) {
                                Text(room.name)
                                Text("\(room.preferredGameName) · \(room.players?.count ?? 0)/\(room.maxPlayers) players"
                                     + (room.hasPassword ? " · Password" : ""))
                                    .font(.caption)
                                if !compatible {
                                    Text("Incompatible room version").font(.caption)
                                }
                            }
                        }
                        .disabled(!compatible || !(1...65535).contains(room.port)
                                  || room.address.isEmpty)
                    }
                }
            }
        }
    }

    private func loadRooms() {
        guard !isLoadingRooms else { return }
        isLoadingRooms = true
        directoryError = nil
        rooms = nil
        let selectedDirectory = directory
        Task {
            do {
                let found = try await PublicRoomDirectory.fetch(from: selectedDirectory)
                if selectedDirectory == directory { rooms = found }
            } catch {
                if selectedDirectory == directory { directoryError = error.localizedDescription }
            }
            isLoadingRooms = false
        }
    }

    private var canConnect: Bool {
        guard AZMultiplayer.isValidNickname(nickname), (1...65535).contains(portNumber) else {
            return false
        }
        return mode == .host ? (3...20).contains(roomName.count) : !trimmedAddress.isEmpty
    }

    private func connect() {
        if mode == .join {
            multiplayer.join(address: trimmedAddress,
                             port: portNumber, nickname: nickname, password: password)
        } else {
            multiplayer.host(name: roomName, port: portNumber, nickname: nickname,
                             password: password, maxMembers: maxMembers)
        }
    }
}

private struct RoomView: View {
    @EnvironmentObject private var multiplayer: MultiplayerSession
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    LabeledContent("Room", value: multiplayer.roomName)
                    if multiplayer.maxMembers > 0 {
                        LabeledContent(
                            "Players",
                            value: "\(multiplayer.members.count) of \(multiplayer.maxMembers)")
                    }
                    ForEach(multiplayer.members, id: \.self) { member in
                        Text(member)
                            .swipeActions {
                                if multiplayer.isHosting || multiplayer.state == .moderator {
                                    Button("Remove", role: .destructive) {
                                        multiplayer.kick(member)
                                    }
                                }
                            }
                    }
                } header: {
                    Text(multiplayer.isHosting ? "Hosting" : "Connected")
                }

                Section("Chat") {
                    if multiplayer.messages.isEmpty {
                        Text("No messages yet.").foregroundStyle(.secondary)
                    }
                    ForEach(Array(multiplayer.messages.enumerated()), id: \.offset) { _, line in
                        Text(line).font(.callout)
                    }
                }

                Section {
                    Button("Leave Room", role: .destructive) { multiplayer.leave() }
                }
            }

            HStack {
                TextField("Message", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.send)
                    .onSubmit(send)
                Button("Send", action: send)
                    .disabled(draft.isEmpty)
            }
            .padding(10)
            .background(.bar)
        }
    }

    private func send() {
        guard !draft.isEmpty else { return }
        multiplayer.send(draft)
        draft = ""
    }
}
