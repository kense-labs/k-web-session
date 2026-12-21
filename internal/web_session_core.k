namespace web_session_core;
import std;

inline fn hash_sid(sid: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in sid.len { h = (h ^ (sid[i] as u64)) * 1099511628211; }
    return h;
}
