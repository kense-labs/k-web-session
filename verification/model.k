import std;
import web_session from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let nows = [100, 150, 199, 200, 250, 300, 301];
    for ni in 7 {
        for rev in 2 {
            for known in 2 {
                var st = web_session::new_store(200);
                assert(web_session::create_session(st, "sess_alpha1", 99, 100, 200));
                if rev == 1 { assert(web_session::revoke_session(st, "sess_alpha1")); }
                let sid = if known == 1 { "sess_alpha1" } else { "sess_other2" };
                let r = web_session::load_session(st, sid, nows[ni]);
                let exp = known == 1 && rev == 0 && nows[ni] < 300;
                let post = if exp {
                    r.rc == 0 && r.user_id == 99 && r.remaining_sec == 300 - nows[ni]
                } else {
                    r.rc != 0 && r.user_id == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
