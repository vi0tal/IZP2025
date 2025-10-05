const std = @import("std");

fn customExit(stdout: anytype, found: []const u8, exact: bool, string: []const u8) noreturn {
    if ((found.len == 0) and !exact) {
        stdout.print("Not found\n", .{}) catch {
            std.process.exit(1);
        };
        std.process.exit(0);
    } else if ((found.len == 0) and exact) {
        printFound(stdout, string) catch {
            std.process.exit(1);
        };
        std.process.exit(0);
    } else if ((found.len != 0) and exact) {
        printFound(stdout, string) catch {
            std.process.exit(1);
        };
        stdout.print("Enable: {s}\n", .{found}) catch {
            std.process.exit(1);
        };
        std.process.exit(0);
    } else {
        stdout.print("Enable: {s}\n", .{found}) catch {
            std.process.exit(1);
        };
        std.process.exit(0);
    }
}

fn printFound(stdout: anytype, string: []const u8) anyerror!void {
    try stdout.print("Found: ", .{});
    for (string) |c| {
        try stdout.print("{c}", .{toUpperCase(c)});
    }
    try stdout.print("\n", .{});
}

fn inString(string: []const u8, c: u8) bool {
    for (string) |e| {
        if (c == e) {
            return true;
        }
    }
    return false;
}

fn stringToUpperCase(string: []u8) void {
    var i: usize = 0;
    while (i < string.len) {
        string[i] = toUpperCase(string[i]);
        i += 1;
    }
}

fn toUpperCase(c: u8) u8 {
    if (c >= 'a' and c <= 'z') {
        return c - ('a' - 'A'); // convert to uppercase
    }
    return c;
}

pub fn main() anyerror!void {
    const stdout = std.io.getStdOut().writer();
    const stdin = std.io.getStdIn().reader();

    var args = try std.process.argsWithAllocator(std.heap.page_allocator);
    defer args.deinit();

    _ = args.next(); // program name
    var string: []const u8 = "";
    if (args.next()) |argument| {
        string = argument;
    }
    var found: [255]u8 = undefined;
    var foundSize: usize = 0;

    var exact: bool = false;
    while (true) {
        var c = stdin.readByte() catch {
            customExit(stdout, found[0..foundSize], exact, string);
        };

        c = toUpperCase(c);

        var i: usize = 0;
        while (c != '\n') {
            if (i >= string.len) {
                if (!inString(found[0..foundSize], c)) {
                    if (foundSize != 100) {
                        found[foundSize] = c;
                        foundSize += 1;
                    } else {
                        try stdout.print("Input too long\n", .{});
                        std.process.exit(1);
                    }
                }
                break;
            }

            const s = toUpperCase(string[i]);
            if (c != s) {
                break;
            }

            i += 1;
            c = stdin.readByte() catch {
                if (i == string.len) {
                    exact = true;
                }
                customExit(stdout, found[0..foundSize], exact, string);
            };
            c = toUpperCase(c);
        }
        if ((c == '\n') and (i == string.len)) {
            exact = true;
        } else {
            while (c != '\n') {
                c = stdin.readByte() catch {
                    customExit(stdout, found[0..foundSize], exact, string);
                };
            }
        }
    }
    if (!found and !exact) {
        try stdout.print("Not found\n", .{});
    }
    std.process.exit(1);
}
