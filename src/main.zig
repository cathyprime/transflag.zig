const std = @import("std");

const Color = struct { u8, u8, u8 };

var use_colors = true;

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

        if (use_colors) try w.print(foreground, self.color);
        if (use_colors) try w.print(background, self.color);
        try w.print("{s}", .{ self.text });
        if (use_colors) try w.print(ansi_reset, .{});
    }
};

const flag_line = "t4t" ** 7;

const blue = Color{91, 206, 250};
const pink = Color{245, 169, 184};
const white = Color{255, 255, 255};

const trans_flag = [_]Colored_String {
    .{ .text = flag_line, .color = blue },
    .{ .text = flag_line, .color = pink },
    .{ .text = flag_line, .color = white },
    .{ .text = flag_line, .color = pink },
    .{ .text = flag_line, .color = blue },
};

const lesbian_flag = [_]Colored_String {
    .{ .text = flag_line, .color = Color{213, 45, 0} },
    .{ .text = flag_line, .color = Color{239, 118, 39} },
    .{ .text = flag_line, .color = Color{255, 255, 255} },
    .{ .text = flag_line, .color = Color{181, 86, 144} },
    .{ .text = flag_line, .color = Color{163, 2, 98} },
};

pub fn main(init: std.process.Init) !void {
    const space_between = " " ** 4;

    const buf_count = comptime std.fmt.count(space_between ++ (flag_line ** 2), .{});
    var buf: [buf_count]u8 = undefined;

    var fwriter = std.Io.File.stdout().writer(init.io, &buf);
    const w = &fwriter.interface;

    const no_color = if (init.environ_map.get("NO_COLOR")) |v| v.len > 0 else false;
    const clicolor_force = if (init.environ_map.get("CLICOLOR_FORCE")) |v| v.len > 0 else false;
    const mode = try std.Io.Terminal.Mode.detect(init.io, .stdout(), no_color, clicolor_force);
    use_colors = mode != .no_color;

    for (trans_flag, lesbian_flag) |trans_part, lesbian_part| {
        try w.print("{f}" ++ space_between ++ "{f}\n", .{ trans_part, lesbian_part });
    }
    try w.flush();
}
