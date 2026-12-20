namespace messaging_delayed_core;
import std;

fn count_due(due_at: i64[16], active: bool[16], n: i64, now_sec: i64) -> i64 {
    var c: i64 = 0;
    for i in n { if active[i] && due_at[i] <= now_sec { c += 1; } }
    return c;
}
