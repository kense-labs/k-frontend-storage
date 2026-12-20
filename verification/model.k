import std;
import frontend_storage from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for u_i in 0..3 {
        for k_i in 0..3 {
            for v_i in 0..3 {
                let used = u_i * 6;
                let key: const u8[:] = if k_i == 0 { "" } else if k_i == 1 { "k" } else { "longkey" };
                let val: const u8[:] = if v_i == 0 { "" } else if v_i == 1 { "ab" } else { "0123456789" };
                var ws = frontend_storage::WebStorage { used_bytes: used, quota_bytes: 16, keys: 0 };
                let delta = key.len + val.len;
                let exp = key.len > 0 && used + delta <= 16;
                let r = frontend_storage::store_key(ws, key, val);
                let post = if exp {
                    r.rc == 0 && ws.used_bytes == used + delta && r.remaining == 16 - ws.used_bytes && ws.keys == 1
                } else {
                    r.rc > 0 && ws.used_bytes == used && ws.keys == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
