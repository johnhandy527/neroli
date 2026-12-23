// Copyright 2026 Citra Emulator Project / Azahar Emulator Project
// Licensed under GPLv3 or any later version
// Refer to the LICENSE.txt file included.

#include <optional>
#include <catch2/catch_test_macros.hpp>
#include "network/network.h"

namespace {
struct NetworkGuard {
    bool initialized = Network::Init();
    ~NetworkGuard() {
        if (initialized) {
            Network::Shutdown();
        }
    }
};
} // namespace

TEST_CASE("Room member handles an idle leave and an invalid address", "[network]") {
    NetworkGuard network;
    REQUIRE(network.initialized);
    auto member = Network::GetRoomMember().lock();
    REQUIRE(member);

    // A game can end before its player joins a room.
    std::optional<u32> slots_on_leave;
    auto state_callback = member->BindOnStateChanged([&](const auto& state) {
        if (state == Network::RoomMember::State::Idle) {
            slots_on_leave = member->GetRoomInformation().member_slots;
        }
    });
    REQUIRE(member->GetRoomInformation().member_slots == 0);
    member->Leave();
    REQUIRE(member->GetState() == Network::RoomMember::State::Idle);

    std::optional<Network::RoomMember::Error> error;
    auto callback = member->BindOnError([&](const auto& value) { error = value; });
    member->Join("Alice", "console-A", "invalid hostname !", 24872, 0, Network::NoPreferredMac,
                 "");
    REQUIRE(error == Network::RoomMember::Error::CouldNotConnect);
    REQUIRE(member->GetState() == Network::RoomMember::State::Idle);
    REQUIRE(slots_on_leave == 0);
    member->Leave();
    member->Unbind(callback);
    member->Unbind(state_callback);
}
