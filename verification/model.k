import std;
import messaging_delayed from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let delays = [-1, 0, 100, 300, 301];
    for cap in 2 {
        for di in 5 {
            var q = messaging_delayed::new_queue(300, 1);
            if cap == 0 { q.count = 1; }
            let before = q.count;
            let r = messaging_delayed::send_later(q, 100, delays[di]);
            let exp = delays[di] >= 0 && delays[di] <= 300 && cap == 1;
            let post = if exp {
                r.rc == 0 && r.deliver_at == 100 + delays[di] && r.ready_now == (delays[di] == 0) && q.count == before + 1
            } else {
                r.rc != 0 && q.count == before
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
