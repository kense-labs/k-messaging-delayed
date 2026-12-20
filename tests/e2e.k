import std;
import messaging_delayed from "..";

fn main() {
    // 01: schedule immediate (0s) and max-horizon delayed messages
    var q = messaging_delayed::new_queue(600, 2);
    let r1 = messaging_delayed::send_later(q, 100, 0);
    assert(r1.ok && r1.ready_now && r1.deliver_at == 100);
    let r2 = messaging_delayed::send_later(q, 100, 600);
    assert(r2.ok && !r2.ready_now && r2.deliver_at == 700);
    assert(messaging_delayed::due_count(q, 100) == 1 && messaging_delayed::due_count(q, 700) == 2);

    // 02: diagnostics for full queue, over-horizon delay, negative delay
    let e1 = messaging_delayed::send_later(q, 100, 10);
    assert(!e1.ok && e1.rc == 2 && messaging_delayed::delayed_diagnostic(e1.rc) == "delayed_queue_full");
    var q2 = messaging_delayed::new_queue(600, 4);
    let e2 = messaging_delayed::send_later(q2, 100, 601);
    assert(!e2.ok && e2.rc == 1 && messaging_delayed::delayed_diagnostic(e2.rc) == "invalid_delay_duration");
    let e3 = messaging_delayed::send_later(q2, 100, -1);
    assert(!e3.ok && e3.rc == 1);

    // 03: isolated replay
    let r3 = messaging_delayed::send_later(q2, 50, 30);
    assert(r3.ok && r3.deliver_at == 80 && q2.count == 1);
    // diagnostic coverage
    assert(messaging_delayed::delayed_diagnostic(0) == "ok");
    assert(messaging_delayed::delayed_diagnostic(1) == "invalid_delay_duration");
    assert(messaging_delayed::delayed_diagnostic(2) == "delayed_queue_full");
    assert(messaging_delayed::delayed_diagnostic(99) == "unknown_delayed_error");
    assert(messaging_delayed::delayed_diagnostic(-1) == "unknown_delayed_error");
    print("E2E OK");
}
