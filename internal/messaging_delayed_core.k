namespace messaging_delayed_core;
import std;

inline fn count_due(due_at: const i64[16]&, active: const bool[16]&, n: i64, now_sec: i64) -> i64 {
    var c: i64 = 0;
    for i in n { if active[(i) & 15] && due_at[(i) & 15] <= now_sec { c += 1; } }
    return c;
}
