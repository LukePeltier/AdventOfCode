const std = @import("std");
const day01 = @import("day01.zig");
const day02 = @import("day02.zig");
const day03 = @import("day03.zig");

const usage =
    \\usage: zig build run -- <day> [part] [-e]
    \\  day   1-25
    \\  part  1 or 2 (default 1)
    \\  -e    use the example input instead of the real one
    \\
;

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    var day: ?u8 = null;
    var part: u8 = 1;
    var example = false;
    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "-e")) {
            example = true;
        } else if (day == null) {
            day = std.fmt.parseInt(u8, arg, 10) catch fail("invalid day: {s}", .{arg});
        } else {
            part = std.fmt.parseInt(u8, arg, 10) catch fail("invalid part: {s}", .{arg});
        }
    }

    const d = day orelse {
        std.debug.print(usage, .{});
        return;
    };
    if (part != 1 and part != 2) fail("part must be 1 or 2, got {d}", .{part});

    const path = if (example)
        try std.fmt.allocPrint(arena, "../examples/day{d:0>2}.example", .{d})
    else
        try std.fmt.allocPrint(arena, "../inputs/day{d:0>2}.input", .{d});
    const input = std.Io.Dir.cwd().readFileAlloc(init.io, path, arena, .unlimited) catch |err|
        fail("can't read {s}: {t}", .{ path, err });

    const result: u64 = switch (d) {
        1 => switch (part) {
            1 => try day01.part1(input, arena),
            2 => try day01.part2(input, arena),
            else => fail("day {d} part {d} not solved yet", .{ d, part }),
        },
        2 => switch (part) {
            1 => try day02.part1(input, arena),
            2 => try day02.part2(input, arena),
            else => fail("day {d} part {d} not solved yet", .{ d, part }),
        },
        3 => switch (part) {
            1 => try day03.part1(input, arena),
            2 => try day03.part2(input, arena),
            else => fail("day {d} part {d} not solved yet", .{ d, part }),
        },
        else => fail("day {d} not solved yet", .{d}),
    };

    std.debug.print("day {d} part {d}{s}: {d}\n", .{ d, part, if (example) " (example)" else "", result });
}

fn fail(comptime fmt: []const u8, args: anytype) noreturn {
    std.debug.print("error: " ++ fmt ++ "\n\n" ++ usage, args);
    std.process.exit(2);
}

test {
    _ = day01;
    _ = day02;
    _ = day03;
}
