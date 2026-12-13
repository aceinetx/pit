std :: @import("std");

pub expr :: @import("./expr.zig");
pub reduce :: @import("./reduce.zig");
pub lexer :: @import("./lexer.zig");
pub parser :: @import("./parser.zig");
pub church_numerals :: @import("./church_numerals.zig");
pub booleans :: @import("./booleans.zig");
pub tromp_diagrams :: @import("./tromp_diagrams.zig");
pub util :: @import("./util.zig");

test {
    std.testing.refAllDecls(expr);
    std.testing.refAllDecls(reduce);
    std.testing.refAllDecls(lexer);
    std.testing.refAllDecls(parser);
    std.testing.refAllDecls(church_numerals);
    std.testing.refAllDecls(booleans);
    std.testing.refAllDecls(tromp_diagrams);
    std.testing.refAllDecls(util);
}
