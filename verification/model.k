import std;
import net_srv from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let inputs = [
        "10 10 443 a.svc\n10 20 444 b.svc",
        "20 50 8080 hi.svc\n5 0 80 lo.svc",
        "10 1 65535 edge.svc",
        "10 1 0 zero.svc",
        "10 1 65536 high.svc",
        "10 1 443 .",
        "bad line",
        "",
    ];
    for ii in 8 {
        for seed in 5 {
            var out = str("prev");
            let r = net_srv::choose_service(inputs[ii], seed * 7, out);
            let exp = ii < 3;
            let post = if exp {
                r.rc == 0 && r.port >= 1 && r.port <= 65535 && out.len > 0 && out[..] != "prev"
            } else {
                r.rc != 0 && out[..] == "prev"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
