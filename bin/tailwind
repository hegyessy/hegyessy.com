#!/usr/bin/env escript
%% -*- erlang -*-
-mode(compile).
main([]) ->
    Root = filename:dirname(filename:dirname(filename:absname(escript:script_name()))),
    BuildRoot = ancestor(Root),
    Sources = [filename:join(BuildRoot, "apps/zev_tailwind/src/zev_tailwind.erl") |
        lists:append([filelib:wildcard(filename:join([BuildRoot, "_build/*/lib/zev_tailwind", Path])) ||
            Path <- ["src/zev_tailwind.erl", "apps/zev_tailwind/src/zev_tailwind.erl"]])],
    case [P || P <- Sources, filelib:is_regular(P)] of
        [Source | _] ->
            case compile:file(Source, [binary, report_errors, report_warnings, warnings_as_errors]) of
                {ok, zev_tailwind, Beam} ->
                    {module, zev_tailwind} = code:load_binary(zev_tailwind, Source, Beam),
                    try zev_tailwind:build(Root)
                    catch throw:{tailwind_error, Message} ->
                        io:format(standard_error, "Tailwind: ~ts~n", [Message]), halt(1)
                    end;
                _ -> halt(1)
            end;
        [] -> io:put_chars(standard_error,
            "Tailwind library not found. Run rebar3 get-deps, then rebuild.\n"), halt(1)
    end;
main(_) -> io:put_chars(standard_error, "Usage: escript bin/tailwind\n"), halt(1).
ancestor(Dir) ->
    case filelib:is_regular(filename:join(Dir, "rebar.config")) of
        true -> Dir;
        false ->
            case filename:dirname(Dir) of
                Dir -> io:put_chars(standard_error, "Cannot find rebar.config.\n"), halt(1);
                Parent -> ancestor(Parent)
            end
    end.
