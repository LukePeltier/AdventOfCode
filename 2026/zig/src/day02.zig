const std = @import("std");

const Letter = enum { r, o, y, g, b, v };

const SortedLetter = enum { r, v, b, g, y, o };

fn lessThan(_: void, a: u8, b: u8) bool {
    return @backingInt(sortOrderFromChar(a) catch SortedLetter.r) < @backingInt(sortOrderFromChar(b) catch SortedLetter.r);
}

const values = [6][6]u8{
    // r  o  y  g  b  v
    .{ 6, 1, 2, 3, 4, 5 }, // r
    .{ 5, 6, 1, 2, 3, 4 }, // o
    .{ 4, 5, 6, 1, 2, 3 }, // y
    .{ 3, 4, 5, 6, 1, 2 }, // g
    .{ 2, 3, 4, 5, 6, 1 }, // b
    .{ 1, 2, 3, 4, 5, 6 }, // v
};

fn get(at: Letter, to: Letter) u8 {
    return values[@backingInt(at)][@backingInt(to)];
}

fn letterFromChar(ch: u8) !Letter {
    return std.meta.stringToEnum(Letter, &.{ch}) orelse error.UnknownInput;
}

fn sortOrderFromChar(ch: u8) !SortedLetter {
    return std.meta.stringToEnum(SortedLetter, &.{ch}) orelse error.UnknownInput;
}

pub fn part1(input: []const u8, _: std.mem.Allocator) !u64 {
    var current_letter: Letter = Letter.r;
    var distance: u64 = 0;
    const clean_input = std.mem.trimEnd(u8, input, "\n");

    for (clean_input) |char| {
        const to_letter: Letter = try letterFromChar(char);
        distance += get(current_letter, to_letter);
        std.debug.print("{s} => {s}, total {d}\n", .{ @tagName(current_letter), @tagName(to_letter), distance });
        current_letter = to_letter;
    }

    return distance;
}

pub fn part2(input: []const u8, gpa: std.mem.Allocator) !u64 {
    var current_letter: Letter = Letter.r;
    var distance: u64 = 0;
    const trimmed = std.mem.trimEnd(u8, input, "\n");
    const clean_input = try gpa.dupe(u8, trimmed);
    defer gpa.free(clean_input);
    std.mem.sort(u8, clean_input, {}, lessThan);
    for (clean_input) |char| {
        const to_letter: Letter = try letterFromChar(char);
        distance += get(current_letter, to_letter);
        std.debug.print("{s} => {s}, total {d}\n", .{ @tagName(current_letter), @tagName(to_letter), distance });
        current_letter = to_letter;
    }

    return distance;
}

test "day02 part1 example" {
    try std.testing.expectEqual(16, try part2(@embedFile("day02_example"), std.testing.allocator));
}
