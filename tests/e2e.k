import std;
import net_srv from "..";

fn main() {
    // 01: lowest priority wins, weight distribution works deterministically
    let recs = "20 100 8443 backup.svc\n10 10 443 a.svc\n10 30 443 b.svc";
    var tgt: u8[>..] = [];
    let c0 = net_srv::choose_service(recs, 5, tgt);
    assert(c0.ok && c0.priority == 10 && c0.port == 443 && c0.candidates == 2 && tgt[..] == "a.svc");
    let c1 = net_srv::choose_service(recs, 15, tgt);
    assert(c1.ok && c1.priority == 10 && tgt[..] == "b.svc");

    // 02: diagnostics for bad port, root target ".", malformed line
    var err_tgt = str("keep");
    let e1 = net_srv::choose_service("10 5 0 a.svc", 0, err_tgt);
    assert(!e1.ok && e1.rc == 3 && net_srv::srv_diagnostic(e1.rc) == "invalid_srv_bounds" && err_tgt[..] == "keep");
    let e2 = net_srv::choose_service("10 5 443 .", 0, err_tgt);
    assert(!e2.ok && e2.rc == 4 && net_srv::srv_diagnostic(e2.rc) == "service_unavailable_root_target");

    // 03: zero-weight tier fallback & replay stability
    var z_tgt: u8[>..] = [];
    let z = net_srv::choose_service("5 0 8080 first.svc\n5 0 8081 second.svc", 99, z_tgt);
    assert(z.ok && z.port == 8080 && z_tgt[..] == "first.svc");
    // diagnostic coverage
    assert(net_srv::srv_diagnostic(0) == "ok");
    assert(net_srv::srv_diagnostic(1) == "empty_records");
    assert(net_srv::srv_diagnostic(2) == "malformed_srv_record");
    assert(net_srv::srv_diagnostic(3) == "invalid_srv_bounds");
    assert(net_srv::srv_diagnostic(4) == "service_unavailable_root_target");
    assert(net_srv::srv_diagnostic(99) == "unknown_srv_error");
    assert(net_srv::srv_diagnostic(-1) == "unknown_srv_error");
    // edge coverage
    let e3 = net_srv::choose_service("", 0, err_tgt);
    assert(!e3.ok && e3.rc == 1);
    let e4 = net_srv::choose_service("badline", 0, err_tgt);
    assert(!e4.ok && e4.rc == 2);
    let e5 = net_srv::choose_service("\n\n", 0, err_tgt);
    assert(!e5.ok && e5.rc == 1);
    var many: u8[>..] = [];
    for k in 0..17 { many.append("10 1 80 a.svc\n"); }
    let e6 = net_srv::choose_service(many[..], 0, err_tgt);
    assert(!e6.ok && e6.rc == 3);
    print("E2E OK");
}
