namespace web_session;
import std;
import .internal.web_session_core;

struct SessionStore {
    hashes:   u64[16]  = [0; 16],
    user_ids: i64[16]  = [0; 16],
    abs_exp:  i64[16]  = [0; 16],
    idle_exp: i64[16]  = [0; 16],
    revoked:  bool[16] = [false; 16],
    count:    i64      = 0,
    idle_ttl: i64      = 300,
}

struct SessionResult {
    ok:            bool = false,
    rc:            i64  = 0,
    user_id:       i64  = 0,
    remaining_sec: i64  = 0,
}

inline fn new_store(idle_ttl: i64) -> SessionStore {
    var t = idle_ttl;
    if t < 1 { t = 1; }
    return SessionStore { idle_ttl: t, .. };
}

inline fn session_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_session_id"; }
    if rc == 2 { return "session_not_found"; }
    if rc == 3 { return "session_revoked"; }
    if rc == 4 { return "session_expired"; }
    return "unknown_session_error";
}

inline fn create_session(st: SessionStore&, sid: const u8[:], user_id: i64, now_sec: i64, abs_ttl: i64) -> bool {
    if sid.len < 8 || abs_ttl <= 0 || st.count >= 16 { return false; }
    st.hashes[(st.count) & 15] = web_session_core::hash_sid(sid);
    st.user_ids[(st.count) & 15] = user_id;
    st.abs_exp[(st.count) & 15] = now_sec + abs_ttl;
    st.idle_exp[(st.count) & 15] = now_sec + st.idle_ttl;
    st.revoked[(st.count) & 15] = false;
    st.count += 1;
    return true;
}

inline fn revoke_session(st: SessionStore&, sid: const u8[:]) -> bool {
    let h = web_session_core::hash_sid(sid);
    for i in st.count {
        if st.hashes[(i) & 15] == h { st.revoked[(i) & 15] = true; return true; }
    }
    return false;
}

inline fn load_session(st: SessionStore&, sid: const u8[:], now_sec: i64) -> SessionResult {
    if sid.len < 8 {
        return SessionResult { ok: false, rc: 1, .. };
    }
    let h = web_session_core::hash_sid(sid);
    var idx: i64 = -1;
    for i in st.count {
        if st.hashes[(i) & 15] == h { idx = i; break; }
    }
    if idx < 0 {
        return SessionResult { ok: false, rc: 2, .. };
    }
    if st.revoked[(idx) & 15] {
        return SessionResult { ok: false, rc: 3, .. };
    }
    let exp = st.abs_exp[(idx) & 15];
    let idle = st.idle_exp[(idx) & 15];
    if now_sec >= exp || now_sec >= idle {
        return SessionResult { ok: false, rc: 4, .. };
    }
    // Slide idle window clamped to absolute expiry
    var next_idle = now_sec + st.idle_ttl;
    if next_idle > exp { next_idle = exp; }
    st.idle_exp[(idx) & 15] = next_idle;
    return SessionResult { ok: true, rc: 0, user_id: st.user_ids[(idx) & 15], remaining_sec: exp - now_sec };
}
