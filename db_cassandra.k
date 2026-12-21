namespace db_cassandra;

import std;
import .internal.db_cassandra_core;

struct WideTable {
    rf:    i64     = 3,
    count: i64     = 0,
    pk:    i64[32] = [0; 32],
    ck:    i64[32] = [0; 32],
    val:   i64[32] = [0; 32],
}

struct PartitionPage {
    ok:       bool = false,
    rc:       i64  = 0,
    req_id:   i64  = 0,
    rows:     i64  = 0,
    sum_vals: i64  = 0,
}

inline fn cassandra_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid consistency level or bounds"; }
    return "unavailable replicas for requested consistency";
}

inline fn put_cell(t: WideTable&, pk: i64, ck: i64, val: i64) -> bool {
    if t.count >= 32 || pk <= 0 { return false; }
    let i = t.count;
    t.pk[(i) & 31] = pk;
    t.ck[(i) & 31] = ck;
    t.val[(i) & 31] = val;
    t.count = i + 1;
    return true;
}

inline fn fetch_partition(t: WideTable&, req_id: i64, pk: i64, ck_lo: i64, ck_hi: i64, cl: i64, alive_replicas: i64) -> PartitionPage {
    if req_id <= 0 || pk <= 0 || ck_lo > ck_hi || cl < 1 || cl > 3 || t.rf <= 0 {
        return PartitionPage { ok: false, rc: 1, req_id: req_id, rows: 0, sum_vals: 0 };
    }
    let need = db_cassandra_core::required_replicas(t.rf, cl);
    if alive_replicas < need {
        return PartitionPage { ok: false, rc: 2, req_id: req_id, rows: 0, sum_vals: 0 };
    }
    var rows:  i64 = 0;
    var total: i64 = 0;
    for i in 0..t.count {
        if t.pk[(i) & 31] == pk && t.ck[(i) & 31] >= ck_lo && t.ck[(i) & 31] <= ck_hi {
            rows += 1;
            total += t.val[(i) & 31];
        }
    }
    return PartitionPage { ok: true, rc: 0, req_id: req_id, rows: rows, sum_vals: total };
}
