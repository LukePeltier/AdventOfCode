const std = @import("std");

const Coord = struct { row: u64, col: u64 };

pub fn part1(input: []const u8, gpa: std.mem.Allocator) !u64 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var map: std.array_hash_map.Auto(Coord, bool) = .empty;
    var line_num: u64 = 0;
    var count: u64 = 0;
    while (lines.next()) |line| {
        var col_num: u64 = 0;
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

test "day03 part1 example" {
    try std.testing.expectEqual(2, try part1(@embedFile("day03_example"), std.testing.allocator));
}
