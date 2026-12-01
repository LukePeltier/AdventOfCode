const std = @import("std");

const ByValueDesc = struct {
    keys: []const u32,
    values: []const u32,
    pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
        return ctx.values[a] > ctx.values[b];
    }
};

const ByValueAsc = struct {
    keys: []const u32,
    values: []const u32,
    pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
        return ctx.values[a] < ctx.values[b];
    }
};

fn parseSortSolve(input: []const u8, gpa: std.mem.Allocator, comptime SortCtx: type) !u64 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');

    var map: std.array_hash_map.Auto(u32, u32) = .empty;
    defer map.deinit(gpa);

    while (lines.next()) |line| {
        const n = try std.fmt.parseInt(u32, line, 10);
        const gop = try map.getOrPut(gpa, n);
        if (!gop.found_existing) gop.value_ptr.* = 0;
        gop.value_ptr.* += 1;
    }
    map.sort(SortCtx{ .keys = map.keys(), .values = map.values() });

    const n = @min(3, map.count());
    var product: u64 = 1;
    for (map.keys()[0..n], map.values()[0..n]) |k, v| {
        std.debug.print("{d} => {d}\n", .{ k, v });
        product *= k;
    }
    return product;
}

pub fn part1(input: []const u8, gpa: std.mem.Allocator) !u64 {
    return try parseSortSolve(input, gpa, ByValueDesc);
}

pub fn part2(input: []const u8, gpa: std.mem.Allocator) !u64 {
    return try parseSortSolve(input, gpa, ByValueAsc);
}

test "day01 part1 example" {
    try std.testing.expectEqual(186276, try part1(@embedFile("day01_example"), std.testing.allocator));
}
