//! Stable C-ABI v1 exports for `libztemporal.a` / `libztemporal.so` / `ztemporal.{lib,dll}`
//! (matches `include/ztemporal.h`). Zero libc dependency for static builds.

const std = @import("std");
const zt = @import("ztemporal.zig");

const gpa = std.heap.smp_allocator;
const abi_version: u32 = 1;
const version_str: [*:0]const u8 = "0.3.0";

pub const ZTemporalStatus = enum(c_int) {
    ok = 0,
    err_range = 1,
    err_type = 2,
    err_out_of_memory = 3,
    err_io = 4,
    err_invalid_arg = 5,
    err_buffer_too_small = 6,
};

pub const ZTemporalOverflow = enum(c_int) {
    constrain = 0,
    reject = 1,
};

pub const ZTemporalPlainDate = extern struct {
    year: i32,
    month: u8,
    day: u8,
};

pub const ZTemporalPlainTime = extern struct {
    hour: u8,
    minute: u8,
    second: u8,
    millisecond: u16,
    microsecond: u16,
    nanosecond: u16,
};

pub const ZTemporalPlainDateTime = extern struct {
    year: i32,
    month: u8,
    day: u8,
    hour: u8,
    minute: u8,
    second: u8,
    millisecond: u16,
    microsecond: u16,
    nanosecond: u16,
};

pub const ZTemporalInstant = extern struct {
    epoch_seconds: i64,
    subsec_nanoseconds: i32,
};

pub const ZTemporalDuration = extern struct {
    years: f64,
    months: f64,
    weeks: f64,
    days: f64,
    hours: f64,
    minutes: f64,
    seconds: f64,
    milliseconds: f64,
    microseconds: f64,
    nanoseconds: f64,
};

fn mapError(err: zt.TemporalError) ZTemporalStatus {
    return switch (err) {
        error.RangeError => .err_range,
        error.TypeError => .err_type,
        error.OutOfMemory => .err_out_of_memory,
        error.IoError => .err_io,
    };
}

fn toOverflow(ov: ZTemporalOverflow) zt.Overflow {
    return switch (ov) {
        .constrain => .constrain,
        .reject => .reject,
    };
}

fn toZigDuration(d: *const ZTemporalDuration) zt.TemporalError!zt.Duration {
    return zt.Duration.init(
        d.years,
        d.months,
        d.weeks,
        d.days,
        d.hours,
        d.minutes,
        d.seconds,
        d.milliseconds,
        d.microseconds,
        d.nanoseconds,
    );
}

fn fromZigDuration(d: zt.Duration) ZTemporalDuration {
    return .{
        .years = d.years,
        .months = d.months,
        .weeks = d.weeks,
        .days = d.days,
        .hours = d.hours,
        .minutes = d.minutes,
        .seconds = d.seconds,
        .milliseconds = d.milliseconds,
        .microseconds = d.microseconds,
        .nanoseconds = d.nanoseconds,
    };
}

fn toZigInstant(inst: *const ZTemporalInstant) zt.TemporalError!zt.Instant {
    const ns: i128 = @as(i128, inst.epoch_seconds) * 1_000_000_000 + @as(i128, inst.subsec_nanoseconds);
    return zt.Instant.fromEpochNanoseconds(ns);
}

fn fromZigInstant(inst: zt.Instant) ZTemporalInstant {
    const ns = inst.epochNanoseconds();
    const sec = @divFloor(ns, 1_000_000_000);
    const rem = ns - sec * 1_000_000_000;
    return .{
        .epoch_seconds = @intCast(sec),
        .subsec_nanoseconds = @intCast(rem),
    };
}

fn writeCString(src: []const u8, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    if (out_len) |ol| ol.* = src.len;
    const dst = buf orelse return .err_invalid_arg;
    if (buf_len < src.len + 1) return .err_buffer_too_small;
    @memcpy(dst[0..src.len], src);
    dst[src.len] = 0;
    return .ok;
}

export fn ztemporal_abi_version() u32 {
    return abi_version;
}

export fn ztemporal_version() [*:0]const u8 {
    return version_str;
}

export fn ztemporal_status_message(status: ZTemporalStatus) [*:0]const u8 {
    return switch (status) {
        .ok => "ok",
        .err_range => "RangeError",
        .err_type => "TypeError",
        .err_out_of_memory => "OutOfMemory",
        .err_io => "IoError",
        .err_invalid_arg => "InvalidArgument",
        .err_buffer_too_small => "BufferTooSmall",
    };
}

// ---- PlainDate ----

export fn ztemporal_plain_date_init(year: i32, month: i32, day: i32, out: ?*ZTemporalPlainDate) ZTemporalStatus {
    const dst = out orelse return .err_invalid_arg;
    const pd = zt.PlainDate.init(year, month, day, null) catch |e| return mapError(e);
    dst.* = .{ .year = pd.year(), .month = pd.month(), .day = pd.day() };
    return .ok;
}

export fn ztemporal_plain_date_from_iso(iso: ?[*]const u8, iso_len: usize, out: ?*ZTemporalPlainDate) ZTemporalStatus {
    const src = iso orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pd = zt.PlainDate.from(.{ .string = src[0..iso_len] }, .{}) catch |e| return mapError(e);
    dst.* = .{ .year = pd.year(), .month = pd.month(), .day = pd.day() };
    return .ok;
}

export fn ztemporal_plain_date_to_iso(d: ?*const ZTemporalPlainDate, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    const p = d orelse return .err_invalid_arg;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch |e| return mapError(e);
    const str = pd.toString(gpa, .{}) catch |e| return mapError(e);
    defer gpa.free(str);
    return writeCString(str, buf, buf_len, out_len);
}

export fn ztemporal_plain_date_add(
    d: ?*const ZTemporalPlainDate,
    dur: ?*const ZTemporalDuration,
    overflow: ZTemporalOverflow,
    out: ?*ZTemporalPlainDate,
) ZTemporalStatus {
    const p = d orelse return .err_invalid_arg;
    const dp = dur orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch |e| return mapError(e);
    const zdur = toZigDuration(dp) catch |e| return mapError(e);
    const res = pd.add(zdur, toOverflow(overflow)) catch |e| return mapError(e);
    dst.* = .{ .year = res.year(), .month = res.month(), .day = res.day() };
    return .ok;
}

export fn ztemporal_plain_date_subtract(
    d: ?*const ZTemporalPlainDate,
    dur: ?*const ZTemporalDuration,
    overflow: ZTemporalOverflow,
    out: ?*ZTemporalPlainDate,
) ZTemporalStatus {
    const p = d orelse return .err_invalid_arg;
    const dp = dur orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch |e| return mapError(e);
    const zdur = toZigDuration(dp) catch |e| return mapError(e);
    const res = pd.subtract(zdur, toOverflow(overflow)) catch |e| return mapError(e);
    dst.* = .{ .year = res.year(), .month = res.month(), .day = res.day() };
    return .ok;
}

export fn ztemporal_plain_date_compare(a: ?*const ZTemporalPlainDate, b: ?*const ZTemporalPlainDate) i32 {
    const pa = a orelse return 0;
    const pb = b orelse return 0;
    const da = zt.PlainDate.init(pa.year, pa.month, pa.day, null) catch return 0;
    const db = zt.PlainDate.init(pb.year, pb.month, pb.day, null) catch return 0;
    return switch (zt.PlainDate.compare(da, db)) {
        .lt => -1,
        .eq => 0,
        .gt => 1,
    };
}

export fn ztemporal_plain_date_day_of_week(d: ?*const ZTemporalPlainDate) u8 {
    const p = d orelse return 0;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch return 0;
    return pd.dayOfWeek();
}

export fn ztemporal_plain_date_day_of_year(d: ?*const ZTemporalPlainDate) u16 {
    const p = d orelse return 0;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch return 0;
    return pd.dayOfYear();
}

export fn ztemporal_plain_date_days_in_month(d: ?*const ZTemporalPlainDate) u8 {
    const p = d orelse return 0;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch return 0;
    return pd.daysInMonth();
}

export fn ztemporal_plain_date_days_in_year(d: ?*const ZTemporalPlainDate) u16 {
    const p = d orelse return 0;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch return 0;
    return pd.daysInYear();
}

export fn ztemporal_plain_date_in_leap_year(d: ?*const ZTemporalPlainDate) u8 {
    const p = d orelse return 0;
    const pd = zt.PlainDate.init(p.year, p.month, p.day, null) catch return 0;
    return if (pd.inLeapYear()) 1 else 0;
}

// ---- PlainTime ----

export fn ztemporal_plain_time_init(h: i32, m: i32, s: i32, ms: i32, us: i32, ns: i32, out: ?*ZTemporalPlainTime) ZTemporalStatus {
    const dst = out orelse return .err_invalid_arg;
    const pt = zt.PlainTime.init(h, m, s, ms, us, ns) catch |e| return mapError(e);
    dst.* = .{
        .hour = pt.hour,
        .minute = pt.minute,
        .second = pt.second,
        .millisecond = pt.millisecond,
        .microsecond = pt.microsecond,
        .nanosecond = pt.nanosecond,
    };
    return .ok;
}

export fn ztemporal_plain_time_from_iso(iso: ?[*]const u8, iso_len: usize, out: ?*ZTemporalPlainTime) ZTemporalStatus {
    const src = iso orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pt = zt.PlainTime.from(.{ .string = src[0..iso_len] }, .{}) catch |e| return mapError(e);
    dst.* = .{
        .hour = pt.hour,
        .minute = pt.minute,
        .second = pt.second,
        .millisecond = pt.millisecond,
        .microsecond = pt.microsecond,
        .nanosecond = pt.nanosecond,
    };
    return .ok;
}

export fn ztemporal_plain_time_to_iso(t: ?*const ZTemporalPlainTime, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    const p = t orelse return .err_invalid_arg;
    const pt = zt.PlainTime.init(p.hour, p.minute, p.second, p.millisecond, p.microsecond, p.nanosecond) catch |e| return mapError(e);
    const str = pt.toString(gpa, .{}) catch |e| return mapError(e);
    defer gpa.free(str);
    return writeCString(str, buf, buf_len, out_len);
}

// ---- PlainDateTime ----

export fn ztemporal_plain_date_time_from_iso(iso: ?[*]const u8, iso_len: usize, out: ?*ZTemporalPlainDateTime) ZTemporalStatus {
    const src = iso orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pdt = zt.PlainDateTime.from(.{ .string = src[0..iso_len] }, .{}) catch |e| return mapError(e);
    dst.* = .{
        .year = pdt.year(),
        .month = pdt.month(),
        .day = pdt.day(),
        .hour = pdt.hour(),
        .minute = pdt.minute(),
        .second = pdt.second(),
        .millisecond = pdt.millisecond(),
        .microsecond = pdt.microsecond(),
        .nanosecond = pdt.nanosecond(),
    };
    return .ok;
}

export fn ztemporal_plain_date_time_to_iso(dt: ?*const ZTemporalPlainDateTime, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    const p = dt orelse return .err_invalid_arg;
    const pdt = zt.PlainDateTime.init(p.year, p.month, p.day, p.hour, p.minute, p.second, p.millisecond, p.microsecond, p.nanosecond, null) catch |e| return mapError(e);
    const str = pdt.toString(gpa, .{}) catch |e| return mapError(e);
    defer gpa.free(str);
    return writeCString(str, buf, buf_len, out_len);
}

export fn ztemporal_plain_date_time_add(
    dt: ?*const ZTemporalPlainDateTime,
    dur: ?*const ZTemporalDuration,
    overflow: ZTemporalOverflow,
    out: ?*ZTemporalPlainDateTime,
) ZTemporalStatus {
    const p = dt orelse return .err_invalid_arg;
    const dp = dur orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const pdt = zt.PlainDateTime.init(p.year, p.month, p.day, p.hour, p.minute, p.second, p.millisecond, p.microsecond, p.nanosecond, null) catch |e| return mapError(e);
    const zdur = toZigDuration(dp) catch |e| return mapError(e);
    const res = pdt.add(zdur, toOverflow(overflow)) catch |e| return mapError(e);
    dst.* = .{
        .year = res.year(),
        .month = res.month(),
        .day = res.day(),
        .hour = res.hour(),
        .minute = res.minute(),
        .second = res.second(),
        .millisecond = res.millisecond(),
        .microsecond = res.microsecond(),
        .nanosecond = res.nanosecond(),
    };
    return .ok;
}

// ---- Instant ----

export fn ztemporal_instant_from_epoch_ms(epoch_ms: i64, out: ?*ZTemporalInstant) ZTemporalStatus {
    const dst = out orelse return .err_invalid_arg;
    const inst = zt.Instant.fromEpochMilliseconds(epoch_ms) catch |e| return mapError(e);
    dst.* = fromZigInstant(inst);
    return .ok;
}

export fn ztemporal_instant_from_iso(iso: ?[*]const u8, iso_len: usize, out: ?*ZTemporalInstant) ZTemporalStatus {
    const src = iso orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const inst = zt.Instant.from(.{ .string = src[0..iso_len] }) catch |e| return mapError(e);
    dst.* = fromZigInstant(inst);
    return .ok;
}

export fn ztemporal_instant_epoch_ms(inst: ?*const ZTemporalInstant) i64 {
    const p = inst orelse return 0;
    const zi = toZigInstant(p) catch return 0;
    return zi.epochMilliseconds();
}

export fn ztemporal_instant_to_iso(inst: ?*const ZTemporalInstant, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    const p = inst orelse return .err_invalid_arg;
    const zi = toZigInstant(p) catch |e| return mapError(e);
    const str = zi.toString(gpa, .{}) catch |e| return mapError(e);
    defer gpa.free(str);
    return writeCString(str, buf, buf_len, out_len);
}

export fn ztemporal_instant_add(
    inst: ?*const ZTemporalInstant,
    dur: ?*const ZTemporalDuration,
    out: ?*ZTemporalInstant,
) ZTemporalStatus {
    const p = inst orelse return .err_invalid_arg;
    const dp = dur orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const zi = toZigInstant(p) catch |e| return mapError(e);
    const zdur = toZigDuration(dp) catch |e| return mapError(e);
    const res = zi.add(zdur) catch |e| return mapError(e);
    dst.* = fromZigInstant(res);
    return .ok;
}

export fn ztemporal_instant_compare(a: ?*const ZTemporalInstant, b: ?*const ZTemporalInstant) i32 {
    const pa = a orelse return 0;
    const pb = b orelse return 0;
    const ia = toZigInstant(pa) catch return 0;
    const ib = toZigInstant(pb) catch return 0;
    return switch (zt.Instant.compare(ia, ib)) {
        .lt => -1,
        .eq => 0,
        .gt => 1,
    };
}

// ---- Duration ----

export fn ztemporal_duration_from_iso(iso: ?[*]const u8, iso_len: usize, out: ?*ZTemporalDuration) ZTemporalStatus {
    const src = iso orelse return .err_invalid_arg;
    const dst = out orelse return .err_invalid_arg;
    const d = zt.Duration.from(.{ .string = src[0..iso_len] }) catch |e| return mapError(e);
    dst.* = fromZigDuration(d);
    return .ok;
}

export fn ztemporal_duration_to_iso(dur: ?*const ZTemporalDuration, buf: ?[*]u8, buf_len: usize, out_len: ?*usize) ZTemporalStatus {
    const dp = dur orelse return .err_invalid_arg;
    const zdur = toZigDuration(dp) catch |e| return mapError(e);
    const str = zdur.toString(gpa, .{}) catch |e| return mapError(e);
    defer gpa.free(str);
    return writeCString(str, buf, buf_len, out_len);
}
