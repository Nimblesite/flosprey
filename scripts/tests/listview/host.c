// Call the exported layout with short lists and both sides of the cache boundary.
#include "rows.h"
#include <stdio.h>

int main(void) {
    if (osprey_main() != 0) return 1;
    const int counts[] = {0, 1, 5, 6, 7, 1000, 2};
    for (size_t i = 0; i < sizeof counts / sizeof counts[0]; ++i) {
        int n = counts[i];
        long long actual = osprey_list_host_rows(n);
        if (actual != (n < 6 ? n : 6)) {
            fprintf(stderr, "%d items rendered %lld rows\n", n, actual);
            return 1;
        }
    }
    return 0;
}
