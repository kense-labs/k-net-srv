namespace net_srv;
import std;
import .internal.net_srv_core;

struct SrvChoice {
    ok:           bool = false,
    rc:           i64  = 0,
    priority:     i64  = 0,
    weight:       i64  = 0,
    port:         i64  = 0,
    chosen_index: i64  = -1,
    candidates:   i64  = 0,
}

inline fn srv_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty_records"; }
    if rc == 2 { return "malformed_srv_record"; }
    if rc == 3 { return "invalid_srv_bounds"; }
    if rc == 4 { return "service_unavailable_root_target"; }
    return "unknown_srv_error";
}

fn choose_service(records: const u8[:], seed: i64, target_out: u8[>..]&) -> SrvChoice {
    if records.len == 0 {
        return SrvChoice { ok: false, rc: 1, .. };
    }
    var prios:    i64[16] = [0; 16];
    var weights:  i64[16] = [0; 16];
    var ports:    i64[16] = [0; 16];
    var t_starts: i64[16] = [0; 16];
    var t_ends:   i64[16] = [0; 16];
    var count:    i64     = 0;

    var start: i64 = 0;
    for i in 0..records.len + 1 {
        if i == records.len || records[i] == 10 {
            if i > start {
                var pr:   i64 = 0;
                var wt:   i64 = 0;
                var port: i64 = 0;
                var ts:   i64 = 0;
                var te:   i64 = 0;
                if !net_srv_core::parse_srv_line(records[start..i], pr, wt, port, ts, te) {
                    return SrvChoice { ok: false, rc: 2, .. };
                }
                if pr > 65535 || wt > 65535 || port < 1 || port > 65535 {
                    return SrvChoice { ok: false, rc: 3, .. };
                }
                let tgt = net_srv_core::_k_sub(records[..], start + ts, start + te);
                if tgt.len == 1 && tgt[0] == 46 {
                    return SrvChoice { ok: false, rc: 4, .. };
                }
                if count >= 16 {
                    return SrvChoice { ok: false, rc: 3, .. };
                }
                prios[count] = pr;
                weights[count] = wt;
                ports[count] = port;
                t_starts[count] = start + ts;
                t_ends[count] = start + te;
                count += 1;
            }
            start = i + 1;
        }
    }
    if count == 0 {
        return SrvChoice { ok: false, rc: 1, .. };
    }

    var min_p: i64 = prios[0];
    for i in 1..count {
        if prios[(i) & 15] < min_p { min_p = prios[(i) & 15]; }
    }
    var total_w:   i64 = 0;
    var tier_cnt:  i64 = 0;
    var first_idx: i64 = -1;
    for i in count {
        if prios[(i) & 15] == min_p {
            if first_idx < 0 { first_idx = i; }
            total_w += weights[i];
            tier_cnt += 1;
        }
    }

    var pick: i64 = first_idx;
    if total_w > 0 {
        var norm_seed = seed % total_w;
        if norm_seed < 0 { norm_seed += total_w; }
        var acc: i64 = 0;
        for i in count {
            if prios[(i) & 15] == min_p && weights[(i) & 15] > 0 {
                acc += weights[i];
                if norm_seed < acc {
                    pick = i;
                    break;
                }
            }
        }
    }

    target_out.clear();
    target_out.append(net_srv_core::_k_sub(records, t_starts[(pick) & 15], t_ends[(pick) & 15]));
    return SrvChoice {
        ok:           true,
        rc:           0,
        priority:     prios[pick],
        weight:       weights[pick],
        port:         ports[pick],
        chosen_index: pick,
        candidates:   tier_cnt,
    };
}
