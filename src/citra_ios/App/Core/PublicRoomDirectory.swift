// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// The public room directory uses the Citra web service's anonymous GET /lobby API.
struct PublicRoom: Decodable {
    struct Player: Decodable {
        let nickname: String
    }

    let name: String
    let address: String
    let port: Int
    let maxPlayers: Int
    let netVersion: Int
    let hasPassword: Bool
    let preferredGameName: String
    let players: [Player]?
}

enum PublicRoomDirectory {
    private struct Response: Decodable {
        let rooms: [PublicRoom]
    }

    private enum DirectoryError: LocalizedError {
        case invalidAddress
        case requestFailed

        var errorDescription: String? {
            switch self {
            case .invalidAddress:
                return "Enter the HTTPS address of a compatible room directory."
            case .requestFailed:
                return "The room directory did not return a successful response."
            }
        }
    }

    static func fetch(from address: String, session: URLSession = .shared) async throws -> [PublicRoom] {
        let text = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: text),
              components.scheme?.lowercased() == "https",
              components.host?.isEmpty == false,
              components.user == nil, components.password == nil,
              components.query == nil, components.fragment == nil,
              let base = components.url
        else { throw DirectoryError.invalidAddress }

        var request = URLRequest(url: base.appendingPathComponent("lobby"))
        request.setValue("1", forHTTPHeaderField: "api-version")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw DirectoryError.requestFailed
        }
        return try JSONDecoder().decode(Response.self, from: data).rooms
    }
}
