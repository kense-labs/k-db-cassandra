namespace db_cassandra_core;

import std;

// cl: 1=ONE, 2=QUORUM, 3=ALL
fn required_replicas(rf: i64, cl: i64) -> i64 {
    if cl == 1 { return 1; }
    if cl == 2 { return (rf / 2) + 1; }
    return rf;
}
