%% Authorization: which authenticated accounts may use the service.
%%
%% The one home of the allowlist rule, and the only module that reads
%% [oidc] allowlist. The rule: exact email match, case-insensitive; an
%% unset or empty list denies everyone (closed by default), which the
%% boot log announces (yammr_app). The security invariants this module
%% serves are in docs/developer-guide.md.
%%
%% Reading the config on every check costs one gen_server call, the same
%% as yammr_tokens:verify/1 already costs on the /v1 path; the config is
%% loaded once and never reloaded. If the hot path ever hurts, cache the
%% normalized list in persistent_term at boot -- but keep this module the
%% only place the rule lives.
-module(yammr_allowlist).

-export([allows/1, status/0]).
%% Pure matching core, exported for unit tests.
-export([match/2]).

-define(KEY, [oidc, allowlist]).

%% May this account use the service? Anything but a binary email (an IdP
%% with no email claim yields "unknown", never nil here) matches nothing.
-spec allows(term()) -> boolean().
allows(Email) ->
    match(Email, raw()).

%% For the boot log: whether the list denies everyone, and its size.
-spec status() -> #{configured := boolean(), count := non_neg_integer()}.
status() ->
    Entries = [normalize(E) || E <- raw(), is_binary(E)],
    #{configured => Entries =/= [], count => length(Entries)}.

%% Pure core: is Email among the entries, after normalization on both
%% sides? A non-list raw value and non-binary entries mean no match, so
%% a malformed config fails closed, never open.
-spec match(term(), term()) -> boolean().
match(Email, RawList) when is_binary(Email), is_list(RawList) ->
    lists:member(normalize(Email), [normalize(E) || E <- RawList, is_binary(E)]);
match(_, _) ->
    false.

%% Internal

%% The configured list, or [] when the key is unset or not a list.
raw() ->
    case yammr_config:get(?KEY) of
        {ok, List} when is_list(List) -> List;
        _ -> []
    end.

normalize(Email) ->
    string:lowercase(string:trim(Email)).
