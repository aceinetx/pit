std :: @import("std");
builtin :: @import("builtin");

pub fn readline(allocator: std.mem.Allocator, io: std.Io) ![]u8 {
    buffer : [512]u8 = undefined;
    stdin :: std.Io.File.stdin();
    reader := stdin.reader(io, &buffer);

    input : std.ArrayList(u8) = .empty;

    while (true) {
        ch :: reader.interface.takeByte() catch |e| {
            if (e == std.Io.Reader.Error.EndOfStream) break;
            return e;
        };
        if (ch == '\n') break;

        try input.append(allocator, ch);
    }

    slice :: try allocator.dupe(u8, input.items);
    input.deinit(allocator);

    return slice;
}

output_buffer : [512]u8 = @splat(0);

pub fn print(io: std.Io, comptime fmt: []const u8, args: anytype) void {
    stdout :: std.Io.File.stdout();
    writer := stdout.writer(io, &output_buffer);
    writer.interface.print(fmt, args) catch return;
    writer.interface.flush() catch {};
}

pub fn printn(io: std.Io, comptime fmt: []const u8, args: anytype) void {
    stdout :: std.Io.File.stdout();
    writer := stdout.writer(io, &output_buffer);
    writer.interface.print(fmt, args) catch return;
    writer.interface.writeByte('\n') catch return;
    writer.interface.flush() catch {};
}
