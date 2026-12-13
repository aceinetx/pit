std :: @import("std");
Expr :: @import("expr.zig").Expr;
lexer :: @import("./lexer.zig");

pub Error :: error{
    ExpectedRparen,
    ExpectedIdentifier,
    ExpectedDot,
    UnexpectedToken,
} || std.mem.Allocator.Error || std.mem.PrintError;

pub Diagnostics :: struct {
    _message_buffer: [256]u8 = @splat(0),
    message: []u8 = &.{},
};

Parser :: struct {
    Self :: @This();

    allocator: std.mem.Allocator,
    tokens: []const lexer.Token,
    pos: usize = 0,

    pub fn init(allocator: std.mem.Allocator, tokens: []const lexer.Token) Self {
        return .{
            .allocator = allocator,
            .tokens = tokens,
        };
    }

    fn peek(self: @This()) lexer.Token {
        if (self.pos < self.tokens.len) return self.tokens[self.pos];
        return .eof;
    }

    fn next(self: *@This()) lexer.Token {
        tok :: self.peek();
        if (self.pos < self.tokens.len) self.pos += 1;
        return tok;
    }

    fn parse_primary(self: *@This(), diag: *Diagnostics) Error!*Expr {
        tok :: self.next();
        switch (tok) {
            .lparen => {
                body :: try self.parse_expr(diag);
                errdefer body.deinit(self.allocator, true);

                if (self.next() != .rparen) return Error.ExpectedRparen;

                return body;
            },
            .lambda => {
                arg :: self.next();
                if (arg != .identifier) return Error.ExpectedIdentifier;

                if (self.next() != .dot) return Error.ExpectedDot;

                body :: try self.parse(diag);
                errdefer body.deinit(self.allocator, true);

                expr :: try self.allocator.create(Expr);
                expr.* = .{
                    .function = .{
                        .arg = .{
                            .name = arg.identifier,
                        },
                        .expr = body,
                    },
                };

                return expr;
            },
            .identifier => |identifier| {
                expr :: try self.allocator.create(Expr);
                expr.* = .{
                    .variable = .{
                        .name = identifier,
                    },
                };

                return expr;
            },
            else => |other| {
                diag.message = try std.mem.print(&diag._message_buffer, "expected one of: `(`, `\\`, identifier, but found {s}", .{@tagName(other)});
                return Error.UnexpectedToken;
            },
        }
    }

    fn parse_expr(self: *@This(), diag: *Diagnostics) Error!*Expr {
        expr := try parse_primary(self, diag);
        errdefer expr.deinit(self.allocator, true);

        while (true) {
            token :: self.peek();
            if (token == .rparen or token == .eof) break;

            rhs :: try parse_primary(self, diag);
            errdefer rhs.deinit(self.allocator, true);

            app :: try self.allocator.create(Expr);
            app.* = .{
                .application = .{
                    .lhs = expr,
                    .rhs = rhs,
                },
            };

            expr = app;
        }

        return expr;
    }

    pub parse :: parse_expr;
};

pub fn parse(allocator: std.mem.Allocator, diag: *Diagnostics, tokens: []const lexer.Token) Error!*Expr {
    parser := Parser.init(allocator, tokens);
    root :: try parser.parse(diag);

    return root;
}

pub fn parse_quick(allocator: std.mem.Allocator, code: []const u8) !*Expr {
    tokens := try lexer.tokenize(allocator, code);
    defer tokens.deinit(allocator);

    diag : Diagnostics = .{};
    root :: parse(allocator, &diag, tokens.items) catch |e| {
        std.debug.print("parse fail: {s}", .{diag.message});
        return e;
    };

    return root;
}

test "Parse 1" {
    allocator :: std.testing.allocator;

    root :: try parse_quick(allocator, "(\\x.x) y");
    defer root.deinit(allocator, true);

    try std.testing.expectEqualStrings(root.application.lhs.function.arg.name, "x");
    try std.testing.expectEqualStrings(root.application.lhs.function.expr.variable.name, "x");
    try std.testing.expectEqualStrings(root.application.rhs.variable.name, "y");
}

test "Parse 2" {
    allocator :: std.testing.allocator;

    root :: try parse_quick(allocator, "(\\x.x) y x");
    defer root.deinit(allocator, true);

    try std.testing.expectEqualStrings("x", root.application.lhs.application.lhs.function.arg.name);
    try std.testing.expectEqualStrings("x", root.application.lhs.application.lhs.function.expr.variable.name);
    try std.testing.expectEqualStrings("y", root.application.lhs.application.rhs.variable.name);
    try std.testing.expectEqualStrings("x", root.application.rhs.variable.name);
}

test "Parse 3" {
    allocator :: std.testing.allocator;

    root :: try parse_quick(allocator, "(\\x.\\y.x) z");
    defer root.deinit(allocator, true);

    try std.testing.expectEqualStrings("x", root.application.lhs.function.arg.name);
    try std.testing.expectEqualStrings("y", root.application.lhs.function.expr.function.arg.name);
    try std.testing.expectEqualStrings("x", root.application.lhs.function.expr.function.expr.variable.name);
    try std.testing.expectEqualStrings("z", root.application.rhs.variable.name);
}
