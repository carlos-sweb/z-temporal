/*
 * ztemporal.h — Pure-Zig TC39 Temporal C-ABI (v1)
 * https://github.com/carlos-sweb/z-temporal
 * License: MIT
 */

#ifndef ZTEMPORAL_H
#define ZTEMPORAL_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define ZTEMPORAL_ABI_VERSION 1u

typedef enum ZTemporalStatus {
    ZTEMPORAL_OK = 0,
    ZTEMPORAL_ERR_RANGE = 1,
    ZTEMPORAL_ERR_TYPE = 2,
    ZTEMPORAL_ERR_OUT_OF_MEMORY = 3,
    ZTEMPORAL_ERR_IO = 4,
    ZTEMPORAL_ERR_INVALID_ARG = 5,
    ZTEMPORAL_ERR_BUFFER_TOO_SMALL = 6
} ZTemporalStatus;

typedef enum ZTemporalOverflow {
    ZTEMPORAL_OVERFLOW_CONSTRAIN = 0,
    ZTEMPORAL_OVERFLOW_REJECT = 1
} ZTemporalOverflow;

typedef struct ZTemporalPlainDate {
    int32_t  year;
    uint8_t  month;
    uint8_t  day;
} ZTemporalPlainDate;

typedef struct ZTemporalPlainTime {
    uint8_t  hour;
    uint8_t  minute;
    uint8_t  second;
    uint16_t millisecond;
    uint16_t microsecond;
    uint16_t nanosecond;
} ZTemporalPlainTime;

typedef struct ZTemporalPlainDateTime {
    int32_t  year;
    uint8_t  month;
    uint8_t  day;
    uint8_t  hour;
    uint8_t  minute;
    uint8_t  second;
    uint16_t millisecond;
    uint16_t microsecond;
    uint16_t nanosecond;
} ZTemporalPlainDateTime;

typedef struct ZTemporalInstant {
    int64_t  epoch_seconds;
    int32_t  subsec_nanoseconds;
} ZTemporalInstant;

typedef struct ZTemporalDuration {
    double years;
    double months;
    double weeks;
    double days;
    double hours;
    double minutes;
    double seconds;
    double milliseconds;
    double microseconds;
    double nanoseconds;
} ZTemporalDuration;

/* Metadata */
uint32_t    ztemporal_abi_version(void);
const char *ztemporal_version(void);
const char *ztemporal_status_message(ZTemporalStatus status);

/* PlainDate */
ZTemporalStatus ztemporal_plain_date_init(int32_t year, int32_t month, int32_t day, ZTemporalPlainDate *out);
ZTemporalStatus ztemporal_plain_date_from_iso(const char *iso, size_t iso_len, ZTemporalPlainDate *out);
ZTemporalStatus ztemporal_plain_date_to_iso(const ZTemporalPlainDate *d, char *buf, size_t buf_len, size_t *out_len);
ZTemporalStatus ztemporal_plain_date_add(const ZTemporalPlainDate *d, const ZTemporalDuration *dur, ZTemporalOverflow overflow, ZTemporalPlainDate *out);
ZTemporalStatus ztemporal_plain_date_subtract(const ZTemporalPlainDate *d, const ZTemporalDuration *dur, ZTemporalOverflow overflow, ZTemporalPlainDate *out);
int32_t         ztemporal_plain_date_compare(const ZTemporalPlainDate *a, const ZTemporalPlainDate *b);
uint8_t         ztemporal_plain_date_day_of_week(const ZTemporalPlainDate *d);
uint16_t        ztemporal_plain_date_day_of_year(const ZTemporalPlainDate *d);
uint8_t         ztemporal_plain_date_days_in_month(const ZTemporalPlainDate *d);
uint16_t        ztemporal_plain_date_days_in_year(const ZTemporalPlainDate *d);
uint8_t         ztemporal_plain_date_in_leap_year(const ZTemporalPlainDate *d);

/* PlainTime */
ZTemporalStatus ztemporal_plain_time_init(int32_t h, int32_t m, int32_t s, int32_t ms, int32_t us, int32_t ns, ZTemporalPlainTime *out);
ZTemporalStatus ztemporal_plain_time_from_iso(const char *iso, size_t iso_len, ZTemporalPlainTime *out);
ZTemporalStatus ztemporal_plain_time_to_iso(const ZTemporalPlainTime *t, char *buf, size_t buf_len, size_t *out_len);

/* PlainDateTime */
ZTemporalStatus ztemporal_plain_date_time_from_iso(const char *iso, size_t iso_len, ZTemporalPlainDateTime *out);
ZTemporalStatus ztemporal_plain_date_time_to_iso(const ZTemporalPlainDateTime *dt, char *buf, size_t buf_len, size_t *out_len);
ZTemporalStatus ztemporal_plain_date_time_add(const ZTemporalPlainDateTime *dt, const ZTemporalDuration *dur, ZTemporalOverflow overflow, ZTemporalPlainDateTime *out);

/* Instant */
ZTemporalStatus ztemporal_instant_from_epoch_ms(int64_t epoch_ms, ZTemporalInstant *out);
ZTemporalStatus ztemporal_instant_from_iso(const char *iso, size_t iso_len, ZTemporalInstant *out);
int64_t         ztemporal_instant_epoch_ms(const ZTemporalInstant *inst);
ZTemporalStatus ztemporal_instant_to_iso(const ZTemporalInstant *inst, char *buf, size_t buf_len, size_t *out_len);
ZTemporalStatus ztemporal_instant_add(const ZTemporalInstant *inst, const ZTemporalDuration *dur, ZTemporalInstant *out);
int32_t         ztemporal_instant_compare(const ZTemporalInstant *a, const ZTemporalInstant *b);

/* Duration */
ZTemporalStatus ztemporal_duration_from_iso(const char *iso, size_t iso_len, ZTemporalDuration *out);
ZTemporalStatus ztemporal_duration_to_iso(const ZTemporalDuration *dur, char *buf, size_t buf_len, size_t *out_len);

#ifdef __cplusplus
}
#endif

#endif /* ZTEMPORAL_H */
