const std = @import("std");

const Coord = struct { row: u8, col: u8 };

const CoordBits = packed struct(u16) { row: u8, col: u8 };

pub fn part1(input: []const u8, gpa: std.mem.Allocator) !u64 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var map: std.array_hash_map.Auto(Coord, bool) = .empty;
    defer map.deinit(gpa);
    var line_num: u8 = 0;
    var count: u16 = 0;
    while (lines.next()) |line| {
        var col_num: u8 = 0;
        const clean_input = std.mem.trimEnd(u8, line, "\n");
        for (clean_input) |char| {
            if (char == '#') {
                // Log it
                try map.put(gpa, .{ .row = line_num, .col = col_num }, true);

                if (line_num > 0 and col_num > 0) {
                    // Check opposite corner
                    var subtractor = @min(line_num, col_num);
                    while (subtractor > 0) {
                        const check_line = line_num - subtractor;
                        const check_col = col_num - subtractor;
                        if (map.get(.{ .row = check_line, .col = check_col }) orelse false and map.get(.{ .row = line_num, .col = check_col }) orelse false and map.get(.{ .row = check_line, .col = col_num }) orelse false) {
                            //square found
                            count += 1;
                        }

                        subtractor -= 1;
                    }
                }
            }
            col_num += 1;
        }
        line_num += 1;
    }
    return count;
}

fn key(c: CoordBits) u16 {
    return @bitCast(c);
}

pub fn part2(input: []const u8, _: std.mem.Allocator) !u64 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var line_num: u8 = 0;
    var count: u16 = 0;
    var seen: std.StaticBitSet(1 << 16) = .empty;

    while (lines.next()) |line| {
        var col_num: u8 = 0;
        const clean_input = std.mem.trimEnd(u8, line, "\n");
        for (clean_input) |char| {
            if (char == '#') {
                // Log it
                // try map.put(gpa, .{ .row = line_num, .col = col_num }, true);
                const c: CoordBits = .{ .row = line_num, .col = col_num };
                seen.set(key(c));
            }
            col_num += 1;
        }
        line_num += 1;
    }

    var outer = seen.iterator(.{});

    while (outer.next()) |i| {
        const cornerA: CoordBits = @bitCast(@as(u16, @intCast(i)));

        var inner = outer;

        while (inner.next()) |j| {
            const cornerB: CoordBits = @bitCast(@as(u16, @intCast(j)));

            const dx: i16 = @as(i16, cornerB.row) - @as(i16, cornerA.row);
            const dy: i16 = @as(i16, cornerB.col) - @as(i16, cornerA.col);

            const ninetyx: i16 = -dy;
            const ninetyy: i16 = dx;
            const cRow = std.math.cast(u8, @as(i16, cornerA.row) + ninetyx) orelse continue;
            const cCol = std.math.cast(u8, @as(i16, cornerA.col) + ninetyy) orelse continue;
            const dRow = std.math.cast(u8, @as(i16, cornerB.row) + ninetyx) orelse continue;
            const dCol = std.math.cast(u8, @as(i16, cornerB.col) + ninetyy) orelse continue;

            const cornerC: CoordBits = .{ .row = cRow, .col = cCol };
            const cornerD: CoordBits = .{ .row = dRow, .col = dCol };

            if (seen.isSet(key(cornerC)) and seen.isSet(key(cornerD))) {
                count += 1;
            }
        }
    }

    return count / 2;
}

test "day03 part1 example" {
    try std.testing.expectEqual(30, try part1(@embedFile("day03_example"), std.testing.allocator));
}

test "day03 part2 example" {
    try std.testing.expectEqual(196, try part2(@embedFile("day03_example"), std.testing.allocator));
}
