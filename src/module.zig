//! The zigacp barrel: one namespace over `acp`, `acp-schema`, `acp-async`
//! and `acp-mcp`.
//!
//! zigacp is five modules, and a consumer that imports them one by one ends up
//! with `acp.Transport`, `acp_async.FrameTransport` and `schema.agent.StopReason`
//! side by side — three spellings for one protocol, and no way to tell from the
//! name which module a type lives in. This barrel re-exports every symbol the
//! harnesses (zigclaude, zigcodex, ziggrok) consume under its own name, so a
//! consumer imports `zigacp` alone and writes `acp.Transport`,
//! `acp.FrameTransport` and `acp.Agent.StopReason`.
//!
//! The convention: a symbol keeps the name it has in its home module. The
//! connection, the transports and the schema types both sides share sit at the
//! top level; a method and its request and response types sit under the side
//! that serves it — `acp.Agent` for `initialize` and `session/*`, `acp.Client`
//! for `fs/*`, `terminal/*` and `session/request_permission` — and the unstable
//! session/close under `acp.SessionClose`. `acp-test` and `acp-conductor`
//! are not re-exported: nothing downstream uses them.
//!
//! Beside the re-exports, the barrel holds shared implementations that sit
//! above the protocol: `acp.Client.Fs` serves the client's filesystem methods,
//! `acp.Client.Terminal` its terminal methods, and `acp.Meta` names the `_meta`
//! fields more than one harness honours.
//!
//! Only what is consumed is listed. A new consumer adds the symbol here rather
//! than importing the underlying module beside the barrel.

const std = @import("std");
const acp = @import("acp");
const schema = @import("acp-schema");
const acp_async = @import("acp-async");
const acp_mcp = @import("acp-mcp");

// -----------------------------------------------------------------------------
// Connection (acp)

pub const Connection = acp.Connection;
pub const ErrorReply = acp.ErrorReply;
pub const ErrorCodes = schema.@"error";
pub const Dispatcher = acp.Dispatcher;
pub const RequestHandler = acp.RequestHandler;
pub const NotificationHandler = acp.NotificationHandler;
pub const AcpError = acp.AcpError;
/// The ring of recent frames a `Connection` records once given one; zagent's MCP reads keep the last frame so a
/// refusal's own words survive `error.PeerError`.
pub const TraceBuffer = acp.TraceBuffer;

// -----------------------------------------------------------------------------
// Transports (acp, acp-async)

/// The interface every transport implements; a `Connection` takes one.
pub const Transport = acp.Transport;
pub const Frame = acp.Frame;
/// An in-process pair whose reads block until a frame arrives.
pub const FrameTransport = acp_async.FrameTransport;
/// A file-handle pair (a process's stdio) whose reads can be polled mid-turn.
pub const StdioTransport = acp_async.StdioTransport;
/// Runtime settings a `StdioTransport` borrows.
pub const Config = acp_async.Config;

// -----------------------------------------------------------------------------
// MCP (acp-mcp)

/// A read-only view over one MCP server from `session/new` or `session/load`.
pub const McpServer = acp_mcp.McpServer;

// -----------------------------------------------------------------------------
// Shared schema (acp-schema)

pub const ProtocolVersion = schema.ProtocolVersion;
pub const ContentBlock = schema.ContentBlock;
pub const PlanEntry = schema.PlanEntry;
pub const ToolKind = schema.ToolKind;
pub const ToolCallStatus = schema.ToolCallStatus;
pub const ToolCallUpdate = schema.ToolCallUpdate;

// -----------------------------------------------------------------------------
// Agent methods: client → agent (acp-schema `agent`)

/// What an agent serves: its methods and their request and response types.
pub const Agent = struct {
    pub const method_initialize = schema.agent.method_initialize;
    pub const method_session_new = schema.agent.method_session_new;
    pub const method_session_load = schema.agent.method_session_load;
    pub const method_session_list = schema.agent.method_session_list;
    pub const method_session_prompt = schema.agent.method_session_prompt;
    pub const method_session_cancel = schema.agent.method_session_cancel;
    pub const method_session_update = schema.agent.method_session_update;
    pub const method_session_set_mode = schema.agent.method_session_set_mode;
    pub const method_session_set_config_option = schema.agent.method_session_set_config_option;
    pub const method_authenticate = schema.agent.method_authenticate;

    pub const InitializeRequest = schema.agent.InitializeRequest;
    pub const InitializeResponse = schema.agent.InitializeResponse;
    pub const AgentCapabilities = schema.agent.AgentCapabilities;
    pub const AuthMethod = schema.agent.AuthMethod;
    pub const AuthenticateRequest = schema.agent.AuthenticateRequest;
    pub const AuthenticateResponse = schema.agent.AuthenticateResponse;
    pub const NewSessionRequest = schema.agent.NewSessionRequest;
    pub const NewSessionResponse = schema.agent.NewSessionResponse;
    pub const LoadSessionRequest = schema.agent.LoadSessionRequest;
    pub const LoadSessionResponse = schema.agent.LoadSessionResponse;
    pub const ListSessionsRequest = schema.agent.ListSessionsRequest;
    pub const ListSessionsResponse = schema.agent.ListSessionsResponse;
    pub const PromptRequest = schema.agent.PromptRequest;
    pub const CancelNotification = schema.agent.CancelNotification;
    pub const SessionNotification = schema.agent.SessionNotification;
    pub const SessionUpdate = schema.SessionUpdate;
    pub const SessionId = schema.agent.SessionId;
    pub const SessionInfo = schema.agent.SessionInfo;
    pub const StopReason = schema.agent.StopReason;
    pub const McpServerConfig = schema.McpServerConfig;
    pub const McpServerStdio = schema.McpServerStdio;
    pub const McpServerRemote = schema.McpServerRemote;
    pub const McpEnv = schema.McpEnv;
    pub const SetModeRequest = schema.agent.SetModeRequest;
    pub const SetModeResponse = schema.agent.SetModeResponse;
    pub const SetConfigOptionRequest = schema.agent.SetConfigOptionRequest;
    pub const SetConfigOptionResponse = schema.agent.SetConfigOptionResponse;
    pub const SessionMode = schema.SessionMode;
    pub const SessionModeState = schema.SessionModeState;
    pub const SessionConfigOption = schema.SessionConfigOption;
    pub const SessionConfigSelect = schema.SessionConfigSelect;
    pub const SessionConfigSelectOptions = schema.SessionConfigSelectOptions;
    pub const SessionConfigSelectGroup = schema.SessionConfigSelectGroup;
    pub const SessionConfigSelectOption = schema.SessionConfigSelectOption;
    pub const AvailableCommand = schema.AvailableCommand;
};

// -----------------------------------------------------------------------------
// Client methods: agent → client (acp-schema `client`)

/// What a client serves: its methods and their request and response types.
pub const Client = struct {
    pub const method_session_request_permission = schema.client.method_session_request_permission;
    pub const method_fs_read_text_file = schema.client.method_fs_read_text_file;
    pub const method_fs_write_text_file = schema.client.method_fs_write_text_file;
    pub const method_terminal_create = schema.client.method_terminal_create;
    pub const method_terminal_output = schema.client.method_terminal_output;
    pub const method_terminal_wait_for_exit = schema.client.method_terminal_wait_for_exit;
    pub const method_terminal_kill = schema.client.method_terminal_kill;
    pub const method_terminal_release = schema.client.method_terminal_release;

    pub const RequestPermissionRequest = schema.client.RequestPermissionRequest;
    pub const RequestPermissionResponse = schema.client.RequestPermissionResponse;
    pub const PermissionOption = schema.client.PermissionOption;
    pub const PermissionOptionKind = schema.client.PermissionOptionKind;
    pub const ReadTextFileRequest = schema.client.ReadTextFileRequest;
    pub const ReadTextFileResponse = schema.client.ReadTextFileResponse;
    pub const WriteTextFileRequest = schema.client.WriteTextFileRequest;
    pub const WriteTextFileResponse = schema.client.WriteTextFileResponse;
    pub const CreateTerminalRequest = schema.client.CreateTerminalRequest;
    pub const CreateTerminalResponse = schema.client.CreateTerminalResponse;
    pub const TerminalOutputRequest = schema.client.TerminalOutputRequest;
    pub const TerminalOutputResponse = schema.client.TerminalOutputResponse;
    pub const WaitForTerminalExitRequest = schema.client.WaitForTerminalExitRequest;
    pub const WaitForTerminalExitResponse = schema.client.WaitForTerminalExitResponse;
    pub const KillTerminalRequest = schema.client.KillTerminalRequest;
    pub const KillTerminalResponse = schema.client.KillTerminalResponse;
    pub const ReleaseTerminalRequest = schema.client.ReleaseTerminalRequest;
    pub const ReleaseTerminalResponse = schema.client.ReleaseTerminalResponse;

    pub const TerminalEnv = schema.client.TerminalEnv;
    pub const TerminalExitStatus = schema.client.TerminalExitStatus;

    /// Serves `fs/read_text_file` and `fs/write_text_file` on a client's dispatcher.
    pub const Fs = @import("client_fs.zig").ClientFs;
    /// Serves the five `terminal/*` methods on a client's dispatcher, over plain pipes.
    pub const Terminal = @import("client_terminal.zig").ClientTerminal;
};

// -----------------------------------------------------------------------------
// `_meta` keys shared across harnesses

/// Names of `_meta` fields more than one harness honours.
///
/// ACP reserves `_meta` for extensions, and a harness namespaces its own under
/// its name (`_meta.zigafm.replaces`). A field meant to work the same against
/// every harness is not namespaced, and its name lives here so a client and
/// each agent spell it identically.
pub const Meta = struct {
    /// `session/new._meta.instructions`: standing instructions for the session,
    /// as a string. Privileged relative to prompts, so a client never puts
    /// user-supplied text in it. A harness that cannot apply instructions
    /// ignores the field rather than failing the request.
    pub const instructions = "instructions";
};

// -----------------------------------------------------------------------------
// Unstable: session/close (acp-schema `unstable_session.close`)
//
// Present only when built with `-Dunstable_session_close=true`; otherwise
// `unstable_session.close` is an empty struct and a reference to any of these
// is a compile error at the use site, which is where it belongs.

/// The `usage_update` session update, which ACP's stable surface does not yet have.
///
/// Present only when built with `-Dunstable_session_usage=true`; without it,
/// `SessionUpdate` has no usable `usageUpdate` variant.
pub const SessionUsage = struct {
    pub const UsageUpdate = schema.usage_update.UsageUpdate;
    pub const UsageCost = schema.usage_update.UsageCost;
};

/// session/close, which ACP's stable surface does not yet have.
pub const SessionClose = struct {
    pub const method_session_close = schema.unstable_session.close.method_session_close;
    pub const CloseSessionRequest = schema.unstable_session.close.CloseSessionRequest;
    pub const CloseSessionResponse = schema.unstable_session.close.CloseSessionResponse;
};

// -----------------------------------------------------------------------------
// Unit Tests

// `refAllDecls` stops at a namespace's own decls, so the three groups are
// walked explicitly. `SessionClose` does not resolve in a build without the
// flag — zigacp's own default — so it is walked only when the flag is on.
test {
    std.testing.refAllDecls(@This());
    std.testing.refAllDecls(Agent);
    std.testing.refAllDecls(Client);
    std.testing.refAllDecls(Meta);
    if (schema.unstable_session.close_enabled) std.testing.refAllDecls(SessionClose);
    if (schema.usage_update.enabled) std.testing.refAllDecls(SessionUsage);
}

/// The agent side of the id-collision test: answers `ping` only after asking
/// the client something of its own, with the same request id.
const EchoFirst = struct {
    const Self = @This();

    connection: *Connection,

    fn onRequest(ctx: *anyopaque, allocator: std.mem.Allocator, method: []const u8, params: std.json.Value) AcpError!std.json.Value {
        _ = params;
        const self: *Self = @ptrCast(@alignCast(ctx));
        if (!std.mem.eql(u8, method, "ping")) return error.MethodNotFound;
        // Both connections are fresh, so this request is id 1 — the same id
        // as the `ping` the client is still waiting on.
        const answer = try self.connection.request(struct { ok: bool }, "question", .{});
        defer answer.deinit();
        return std.json.parseFromSliceLeaky(std.json.Value, allocator, "{\"pong\":true}", .{}) catch error.OutOfMemory;
    }

    fn serve(connection: *Connection, failure: *?AcpError) void {
        connection.serve() catch |err| {
            failure.* = err;
        };
    }
};

/// The client side: answers the agent's `question`.
fn answerQuestion(ctx: *anyopaque, allocator: std.mem.Allocator, method: []const u8, params: std.json.Value) AcpError!std.json.Value {
    _ = ctx;
    _ = params;
    if (!std.mem.eql(u8, method, "question")) return error.MethodNotFound;
    return std.json.parseFromSliceLeaky(std.json.Value, allocator, "{\"ok\":true}", .{}) catch error.OutOfMemory;
}

test "a peer's request that shares our pending id is served, not taken for the answer" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;

    const pair = try FrameTransport.init(allocator, io);
    defer pair.deinit();

    var agent = Connection.init(allocator, pair.agentTransport());
    var echo = EchoFirst{ .connection = &agent };
    agent.setRequestHandler(.{ .ptr = &echo, .vtable = &.{ .handle = EchoFirst.onRequest } });

    var client = Connection.init(allocator, pair.clientTransport());
    var unused: u8 = 0;
    client.setRequestHandler(.{ .ptr = &unused, .vtable = &.{ .handle = answerQuestion } });

    var failure: ?AcpError = null;
    var serving: std.Io.Group = .init;
    try serving.concurrent(io, EchoFirst.serve, .{ &agent, &failure });

    const answer = try client.request(struct { pong: bool }, "ping", .{});
    defer answer.deinit();
    try std.testing.expect(answer.value.pong);

    pair.close();
    try serving.await(io);
    if (failure) |err| try std.testing.expectEqual(error.TransportClosed, err);
}
