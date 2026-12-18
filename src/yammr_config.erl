-module(yammr_config).
-behaviour(gen_server).

% Yammr config server

%% API
-export([
    start_link/1,
    put/1,
    get/1
]).

%% gen_server callbacks
-export([
    init/1,
    handle_call/3,
    handle_cast/2,
    handle_info/2,
    terminate/2,
    code_change/3
]).

start_link(ConfigPath) ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, [ConfigPath], []).

put(Data) ->
    gen_server:call(?MODULE, {put, Data}).

get(Data) ->
    gen_server:call(?MODULE, {get, Data}).

% Callbacks

init([ConfigPath]) ->
    Config = load_and_parse(ConfigPath),
    {ok, Config}.

handle_call({put, Data}, _From, Config0) ->
    Config1 = maps:merge(Config0, Data),
    case validate(Config1) of
        {ok, Config2} -> {reply, {ok, loaded}, Config2};
        {error, _} = Error -> {reply, Error, Config0}
    end;
handle_call({get, Data}, _From, Config0) ->
    Result = tomerl:get(Config0, Data),
    {reply, Result, Config0};
handle_call(_Request, _From, State) ->
    {reply, ignored, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.

%% Internal functions
load_and_parse(ConfigPath) ->
    {ok, Config1} = tomerl:read_file(ConfigPath),
    case validate(Config1) of
        {ok, Config2} ->
            Config2;
        {error, Reason} ->
            logger:error("Invalid configuration in ~s: ~p", [ConfigPath, Reason]),
            error({invalid_config, Reason})
    end.

%% Only keys whose wrong shape would otherwise fail much later, or fail
%% open, get checked. The allowlist qualifies on both counts: read
%% anywhere else it would silently deny everyone with no hint why.
validate(Config) ->
    case tomerl:get(Config, [oidc, allowlist]) of
        {error, not_found} ->
            {ok, Config};
        {ok, List} when is_list(List) ->
            case lists:all(fun is_binary/1, List) of
                true -> {ok, Config};
                false -> {error, "allowlist entries must be strings"}
            end;
        {ok, _} ->
            {error, "allowlist must be a list of strings"}
    end.
