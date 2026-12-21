namespace net_srv_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_uint_slice(s: const u8[:], start: i64, end: i64) -> i64 {
    if start >= end { return -1; }
    var v: i64 = 0;
    for i in start..end {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 1000000 { return -1; }
    }
    return v;
}

// Parse one line "prio weight port target" into fields; returns target start/end via out params.
inline fn parse_srv_line(
    line:    const u8[:],
    prio:    i64&,
    weight:  i64&,
    port:    i64&,
    t_start: i64&,
    t_end:   i64&,
) -> bool {
    var pos: i64 = 0;
    let n = line.len;
    while pos < n && (line[pos] == 32 || line[pos] == 9) { pos += 1; }
    if pos >= n { return false; }

    var s0 = pos;
    while pos < n && line[pos] != 32 && line[pos] != 9 { pos += 1; }
    let p = parse_uint_slice(line, s0, pos);
    if p < 0 { return false; }

    while pos < n && (line[pos] == 32 || line[pos] == 9) { pos += 1; }
    var s1 = pos;
    while pos < n && line[pos] != 32 && line[pos] != 9 { pos += 1; }
    let w = parse_uint_slice(line, s1, pos);
    if w < 0 { return false; }

    while pos < n && (line[pos] == 32 || line[pos] == 9) { pos += 1; }
    var s2 = pos;
    while pos < n && line[pos] != 32 && line[pos] != 9 { pos += 1; }
    let pt = parse_uint_slice(line, s2, pos);
    if pt < 0 { return false; }

    while pos < n && (line[pos] == 32 || line[pos] == 9) { pos += 1; }
    var s3 = pos;
    while pos < n && line[pos] != 32 && line[pos] != 9 && line[pos] != 13 { pos += 1; }
    if s3 >= pos { return false; }

    prio = p;
    weight = w;
    port = pt;
    t_start = s3;
    t_end = pos;
    return true;
}
