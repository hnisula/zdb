pub fn main() u8 {
    var i: u64 = 0;
    var u: u64 = 0;
    while (i < 4 and u < 5) {
        u += 1;
        i += 1;
    }

    if (i == 4) {
        return 0;
    }

    return 1;
}