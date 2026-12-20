import std;
import frontend_storage from "..";

fn main() {
    var ws = frontend_storage::WebStorage { used_bytes: 0, quota_bytes: 16, keys: 0 };
    let r = frontend_storage::store_key(ws, "theme", "dark");
    assert(r.ok && r.used_bytes == 9 && r.remaining == 7 && ws.keys == 1);

    let ov = frontend_storage::store_key(ws, "token", "12345678");
    assert(!ov.ok && ov.rc == 2 && ws.used_bytes == 9 && ws.keys == 1);
    assert(frontend_storage::storage_diagnostic(ov.rc) == "quota_exceeded_error");

    let ek = frontend_storage::store_key(ws, "", "x");
    assert(!ek.ok && ek.rc == 1);
    assert(frontend_storage::storage_diagnostic(0) == "ok");
    assert(frontend_storage::storage_diagnostic(1) == "invalid_storage_key_or_value");
    assert(frontend_storage::storage_diagnostic(2) == "quota_exceeded_error");
    assert(frontend_storage::storage_diagnostic(99) == "unknown_error");
    print("E2E OK");
}
