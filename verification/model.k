import std;
import db_cassandra from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var t = db_cassandra::WideTable { rf: 3, .. };
    db_cassandra::put_cell(t, 1, 1, 4);
    db_cassandra::put_cell(t, 1, 2, 6);
    var idx: i64 = 0;
    for cl in 1..4 {
        for alive in 0..4 {
            for hi in 0..3 {
                let need = if cl == 1 { 1 } else if cl == 2 { 2 } else { 3 };
                let exp = hi >= 1 && alive >= need;
                let want_r = if hi == 1 { 1 } else { 2 };
                let want_s = if hi == 1 { 4 } else { 10 };
                let r = db_cassandra::fetch_partition(t, 9, 1, 1, hi, cl, alive);
                let post = if exp {
                    r.rc == 0 && r.rows == want_r && r.sum_vals == want_s && r.req_id == 9
                } else {
                    r.rc > 0 && r.rows == 0 && r.req_id == 9
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
