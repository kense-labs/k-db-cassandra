import std;
import db_cassandra from "..";

fn main() {
    var t = db_cassandra::WideTable { rf: 3, .. };
    assert(db_cassandra::put_cell(t, 1, 10, 5));
    assert(db_cassandra::put_cell(t, 1, 20, 7));
    assert(db_cassandra::put_cell(t, 2, 10, 99));

    let r = db_cassandra::fetch_partition(t, 1, 1, 10, 20, 2, 2);
    assert(r.ok && r.rows == 2 && r.sum_vals == 12);

    let bad = db_cassandra::fetch_partition(t, 2, 1, 10, 20, 2, 1);
    assert(!bad.ok && bad.rc == 2 && bad.req_id == 2);
    assert(db_cassandra::cassandra_diagnostic(bad.rc) == "unavailable replicas for requested consistency");

    let all_ok = db_cassandra::fetch_partition(t, 3, 1, 15, 25, 3, 3);
    assert(all_ok.ok && all_ok.rows == 1 && all_ok.sum_vals == 7);
    // edge coverage
    let inv = db_cassandra::fetch_partition(t, 0, 1, 10, 20, 2, 2);
    assert(!inv.ok && inv.rc == 1 && db_cassandra::cassandra_diagnostic(inv.rc) == "invalid consistency level or bounds");
    print("E2E OK");
}
