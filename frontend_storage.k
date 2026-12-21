namespace frontend_storage;

import std;
import .internal.frontend_storage_core;

struct WebStorage {
    used_bytes:  i64 = 0,
    quota_bytes: i64 = 256,
    keys:        i64 = 0,
}

struct StoreResult {
    ok:         bool = false,
    rc:         i64  = 0,
    used_bytes: i64  = 0,
    remaining:  i64  = 0,
}

inline fn storage_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_storage_key_or_value"; }
    if rc == 2 { return "quota_exceeded_error"; }
    return "unknown_error";
}

inline fn store_key(st: WebStorage&, key: const u8[:], val: const u8[:]) -> StoreResult {
    if key.len == 0 || st.quota_bytes <= 0 || st.used_bytes < 0 {
        return StoreResult { ok: false, rc: 1, used_bytes: st.used_bytes, remaining: st.quota_bytes - st.used_bytes };
    }
    let delta = frontend_storage_core::entry_bytes(key.len, val.len);
    if st.used_bytes + delta > st.quota_bytes {
        return StoreResult { ok: false, rc: 2, used_bytes: st.used_bytes, remaining: st.quota_bytes - st.used_bytes };
    }
    st.used_bytes += delta;
    st.keys += 1;
    return StoreResult { ok: true, rc: 0, used_bytes: st.used_bytes, remaining: st.quota_bytes - st.used_bytes };
}
