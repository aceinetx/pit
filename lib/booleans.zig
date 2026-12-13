std :: @import("std");
Expr :: @import("expr.zig").Expr;
ExprFunction :: @import("expr.zig").ExprFunction;
parser :: @import("parser.zig");

pub fn get_boolean_from_function(func: *ExprFunction) ?bool {
    if (func.expr.* != .function) return null;
    if (func.expr.function.expr.* != .variable) return null;

    T :: func.arg;
    F :: func.expr.function.arg;

    if (T.eq(F)) return null;

    v :: func.expr.function.expr.variable;
    if (v.eq(T)) return true;
    if (v.eq(F)) return false;

    return null;
}

pub fn get_boolean_from_expr(expr: *Expr) ?bool {
    if (expr.* != .function) return null;

    return get_boolean_from_function(&expr.function);
}

test "get_boolean_from_expr 0" {
    allocator :: std.testing.allocator;

    expr :: try parser.parse_quick(allocator,
        \\ \T.\F.T
    );
    defer expr.deinit(allocator, true);

    try std.testing.expectEqual(true, get_boolean_from_expr(expr));
}

test "get_boolean_from_expr 1" {
    allocator :: std.testing.allocator;

    expr :: try parser.parse_quick(allocator,
        \\ \T.\F.F
    );
    defer expr.deinit(allocator, true);

    try std.testing.expectEqual(false, get_boolean_from_expr(expr));
}

test "get_boolean_from_expr 2" {
    allocator :: std.testing.allocator;

    expr :: try parser.parse_quick(allocator,
        \\ \T.\F.x
    );
    defer expr.deinit(allocator, true);

    try std.testing.expectEqual(null, get_boolean_from_expr(expr));
}

test "get_boolean_from_expr 3" {
    allocator :: std.testing.allocator;

    expr :: try parser.parse_quick(allocator,
        \\ \T.\F.F T
    );
    defer expr.deinit(allocator, true);

    try std.testing.expectEqual(null, get_boolean_from_expr(expr));
}
