//! `stdx.rate_limit`: how often each network may ask a server for something (decision 106).
//!
//! A program makes one `PerNetwork` for each of its threads, and shares none. It asks `take` before it
//! does work that a stranger can ask for, with the `Network` of the client's address.
//!
//! The module reads no clock and draws no random bytes: the caller passes both (non-negotiable 4).
const rate_limit_per_network = @import("rate_limit_per_network.zig");
const rate_limit_network = @import("rate_limit_network.zig");

pub const PerNetwork = rate_limit_per_network.PerNetwork;
pub const Options = rate_limit_per_network.Options;
pub const Network = rate_limit_network.Network;

test {
    _ = rate_limit_per_network;
    _ = rate_limit_network;
    _ = @import("constants.zig");
}
