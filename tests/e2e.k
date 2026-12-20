import std;
import web_session from "..";

fn main() {
    // 01: create and load with sliding idle extension
    var st = web_session::new_store(100);
    assert(web_session::create_session(st, "sess_00001", 42, 1000, 300));
    let r1 = web_session::load_session(st, "sess_00001", 1050);
    assert(r1.ok && r1.user_id == 42 && r1.remaining_sec == 250);
    let r2 = web_session::load_session(st, "sess_00001", 1140);
    assert(r2.ok && r2.user_id == 42 && r2.remaining_sec == 160);

    // 02: diagnostics for short id, missing, expired, revoked
    let e1 = web_session::load_session(st, "short", 1140);
    assert(!e1.ok && e1.rc == 1 && web_session::session_diagnostic(e1.rc) == "invalid_session_id");
    let e2 = web_session::load_session(st, "sess_99999", 1140);
    assert(!e2.ok && e2.rc == 2 && web_session::session_diagnostic(e2.rc) == "session_not_found");
    let e3 = web_session::load_session(st, "sess_00001", 1300);
    assert(!e3.ok && e3.rc == 4 && web_session::session_diagnostic(e3.rc) == "session_expired");
    assert(web_session::revoke_session(st, "sess_00001"));
    let e4 = web_session::load_session(st, "sess_00001", 1150);
    assert(!e4.ok && e4.rc == 3 && web_session::session_diagnostic(e4.rc) == "session_revoked");

    // 03: isolated replay
    var st2 = web_session::new_store(50);
    assert(web_session::create_session(st2, "sess_00002", 7, 0, 200));
    assert(web_session::load_session(st2, "sess_00002", 49).ok);
    // diagnostic coverage
    assert(web_session::session_diagnostic(0) == "ok");
    assert(web_session::session_diagnostic(1) == "invalid_session_id");
    assert(web_session::session_diagnostic(2) == "session_not_found");
    assert(web_session::session_diagnostic(3) == "session_revoked");
    assert(web_session::session_diagnostic(4) == "session_expired");
    assert(web_session::session_diagnostic(99) == "unknown_session_error");
    assert(web_session::session_diagnostic(-1) == "unknown_session_error");
    // edge coverage
    assert(!web_session::revoke_session(st, "sess_nonexistent"));
    print("E2E OK");
}
