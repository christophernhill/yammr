-module(yammr_allowlist_tests).

-include_lib("eunit/include/eunit.hrl").

%% match/2 is the whole rule; raw() is one tomerl lookup. These tests
%% pin the rule (exact, case-insensitive, closed on anything odd) and
%% do not start any server.

exact_email_matches_test() ->
    ?assert(yammr_allowlist:match(<<"alice@example.org">>, [<<"alice@example.org">>])),
    ?assertNot(yammr_allowlist:match(<<"alice@example.org">>, [<<"bob@example.org">>])).

case_is_ignored_on_both_sides_test() ->
    List = [<<"Alice@Example.ORG">>],
    ?assert(yammr_allowlist:match(<<"alice@example.org">>, List)),
    ?assert(yammr_allowlist:match(<<"ALICE@EXAMPLE.ORG">>, [<<"Alice@Example.Org">>])).

surrounding_whitespace_is_ignored_test() ->
    ?assert(yammr_allowlist:match(<<"  alice@example.org ">>, [<<"alice@example.org">>])),
    ?assert(yammr_allowlist:match(<<"alice@example.org">>, [<<" alice@example.org  ">>])).

inner_differences_still_count_test() ->
    ?assertNot(yammr_allowlist:match(<<"al ice@example.org">>, [<<"alice@example.org">>])),
    ?assertNot(yammr_allowlist:match(<<"alice@evil.net">>, [<<"alice@example.org">>])).

empty_list_denies_everyone_test() ->
    ?assertNot(yammr_allowlist:match(<<"alice@example.org">>, [])).

unset_or_malformed_key_denies_everyone_test() ->
    %% raw() yields [] for a non-list value; match/2 defends directly too.
    ?assertNot(yammr_allowlist:match(<<"alice@example.org">>, <<"alice@example.org">>)),
    ?assertNot(yammr_allowlist:match(<<"alice@example.org">>, 42)).

non_binary_entries_are_ignored_test() ->
    ?assertNot(yammr_allowlist:match(<<"alice@example.org">>, ['alice@example.org', 123])),
    ?assert(yammr_allowlist:match(<<"alice@example.org">>, [123, <<"alice@example.org">>])).

non_binary_email_matches_nothing_test() ->
    %% In practice the session layer always hands us a binary ("unknown"
    %% when the IdP has no email claim); defend the boundary anyway.
    ?assertNot(yammr_allowlist:match(undefined, [<<"alice@example.org">>])),
    ?assertNot(yammr_allowlist:match("alice@example.org", [<<"alice@example.org">>])).

unknown_claim_matches_nothing_test() ->
    %% The account an IdP reports no email for becomes <<"unknown">>;
    %% it must never authorize, even if someone lists <<"unknown">>.
    ?assertNot(yammr_allowlist:match(<<"unknown">>, [])),
    ?assertNot(yammr_allowlist:match(<<"unknown">>, [<<"alice@example.org">>])).
