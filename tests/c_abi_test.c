#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "ztemporal.h"

int main(void) {
    assert(ztemporal_abi_version() == ZTEMPORAL_ABI_VERSION);
    printf("z-temporal C-ABI v%u (%s)\n", ztemporal_abi_version(), ztemporal_version());

    /* PlainDate parse + add + format */
    ZTemporalPlainDate d;
    assert(ztemporal_plain_date_from_iso("2026-12-13", 10, &d) == ZTEMPORAL_OK);
    assert(d.year == 2026 && d.month == 12 && d.day == 13);
    assert(ztemporal_plain_date_days_in_month(&d) == 31);
    assert(ztemporal_plain_date_in_leap_year(&d) == 0);

    ZTemporalDuration dur = {0};
    dur.days = 20;
    ZTemporalPlainDate d2;
    assert(ztemporal_plain_date_add(&d, &dur, ZTEMPORAL_OVERFLOW_CONSTRAIN, &d2) == ZTEMPORAL_OK);
    assert(d2.year == 2027 && d2.month == 1 && d2.day == 2);
    assert(ztemporal_plain_date_compare(&d, &d2) == -1);

    char buf[64];
    size_t len = 0;
    assert(ztemporal_plain_date_to_iso(&d2, buf, sizeof(buf), &len) == ZTEMPORAL_OK);
    assert(strcmp(buf, "2027-01-02") == 0);

    /* PlainTime */
    ZTemporalPlainTime t;
    assert(ztemporal_plain_time_from_iso("14:30:05.123", 12, &t) == ZTEMPORAL_OK);
    assert(t.hour == 14 && t.minute == 30 && t.second == 5 && t.millisecond == 123);

    /* Instant */
    ZTemporalInstant inst;
    assert(ztemporal_instant_from_iso("2026-12-13T16:00:00Z", 20, &inst) == ZTEMPORAL_OK);
    assert(ztemporal_instant_to_iso(&inst, buf, sizeof(buf), &len) == ZTEMPORAL_OK);
    assert(strcmp(buf, "2026-12-13T16:00:00Z") == 0);

    /* Duration ISO roundtrip */
    ZTemporalDuration parsed_dur;
    assert(ztemporal_duration_from_iso("P1Y2M3DT4H5M6S", 14, &parsed_dur) == ZTEMPORAL_OK);
    assert(parsed_dur.years == 1 && parsed_dur.months == 2 && parsed_dur.days == 3);
    assert(ztemporal_duration_to_iso(&parsed_dur, buf, sizeof(buf), &len) == ZTEMPORAL_OK);
    assert(strcmp(buf, "P1Y2M3DT4H5M6S") == 0);

    /* Negative test */
    assert(ztemporal_plain_date_init(2026, 2, 30, &d) == ZTEMPORAL_ERR_RANGE);

    printf("z-temporal C-ABI assertions OK!\n");
    return 0;
}
