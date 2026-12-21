namespace messaging_delayed;
import std;
import .internal.messaging_delayed_core;

struct DelayedQueue {
    max_delay_sec: i64      = 3600,
    capacity:      i64      = 16,
    due_at:        i64[16]  = [0; 16],
    active:        bool[16] = [false; 16],
    count:         i64      = 0,
}

struct ScheduleResult {
    ok:         bool = false,
    rc:         i64  = 0,
    deliver_at: i64  = 0,
    ready_now:  bool = false,
    queued:     i64  = 0,
}

inline fn new_queue(max_delay_sec: i64, capacity: i64) -> DelayedQueue {
    var md = if max_delay_sec < 1 { 1 } else { max_delay_sec };
    var cap = if capacity < 1 { 1 } else if capacity > 16 { 16 } else { capacity };
    return DelayedQueue { max_delay_sec: md, capacity: cap, .. };
}

inline fn delayed_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_delay_duration"; }
    if rc == 2 { return "delayed_queue_full"; }
    return "unknown_delayed_error";
}

inline fn send_later(q: DelayedQueue&, now_sec: i64, delay_sec: i64) -> ScheduleResult {
    if now_sec < 0 || delay_sec < 0 || delay_sec > q.max_delay_sec {
        return ScheduleResult { ok: false, rc: 1, queued: q.count, .. };
    }
    if q.count >= q.capacity {
        return ScheduleResult { ok: false, rc: 2, queued: q.count, .. };
    }
    let at = now_sec + delay_sec;
    q.due_at[(q.count) & 15] = at;
    q.active[(q.count) & 15] = true;
    q.count += 1;
    return ScheduleResult { ok: true, rc: 0, deliver_at: at, ready_now: delay_sec == 0, queued: q.count };
}

inline fn due_count(q: DelayedQueue, now_sec: i64) -> i64 {
    return messaging_delayed_core::count_due(q.due_at, q.active, q.count, now_sec);
}
