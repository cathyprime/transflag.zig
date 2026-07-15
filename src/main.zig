const std = @import("std");

const Color = struct { u8, u8, u8 };

const Colored_String = struct {
    text: []const u8,
    color: Color,

    pub fn new(text: []const u8, color: Color) Colored_String {
        return .{
            .text = text,
            .color = color
        };
    }

    pub fn format(self: *const Colored_String, w: *std.Io.Writer) std.Io.Writer.Error!void {
        const color_format = ";2;{d};{d};{d}m";
        const foreground = "\x1b[38" ++ color_format;
        const background = "\x1b[48" ++ color_format;
        const ansi_reset = "\x1b[0m";

        try w.print(foreground, self.color);
        try w.print(background, self.color);
        try w.print("{s}", .{ self.text });
        try w.print(ansi_reset, .{});
    }
};

const flag_line = "t4t" ** 7;

const blue = Color{91, 206, 250};
const pink = Color{245, 169, 184};
const white = Color{255, 255, 255};

const trans_flag = [_]Colored_String {
    Colored_String.new(flag_line, blue),
    Colored_String.new(flag_line, pink),
    Colored_String.new(flag_line, white),
    Colored_String.new(flag_line, pink),
    Colored_String.new(flag_line, blue),
};

const lesbian_flag = [_]Colored_String {
    Colored_String.new(flag_line, Color{213, 45, 0}),
    Colored_String.new(flag_line, Color{239, 118, 39}),
    Colored_String.new(flag_line, Color{255, 255, 255}),
    Colored_String.new(flag_line, Color{181, 86, 144}),
    Colored_String.new(flag_line, Color{163, 2, 98}),
};

pub fn main(init: std.process.Init) !void {
    const space_between = " " ** 4;

    const buf_count = comptime std.fmt.count(space_between ++ (flag_line ** 2), .{});
    var buf: [buf_count]u8 = undefined;

    var fwriter = std.Io.File.stdout().writer(init.io, &buf);
    const w = &fwriter.interface;

    for (trans_flag, lesbian_flag) |trans_part, lesbian_part| {
        try w.print("{f}" ++ space_between ++ "{f}\n", .{ trans_part, lesbian_part });
    }
    try w.flush();
}
