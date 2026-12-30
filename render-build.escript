#!/usr/bin/env escript
%% Install Equity in Render's static export. Keep font data out of build logs.
-mode(compile).

main([]) ->
    Css = "public/static/built/tailwind.css",
    {ok, Styles} = file:read_file(Css),
    Variants = [{"regular", 400, "normal"}, {"bold", 700, "normal"},
                {"italic", 400, "italic"}, {"bold_italic", 700, "italic"}],
    %% Validate every input before writing any files.
    Fonts = [font(Name, Weight, Style) || {Name, Weight, Style} <- Variants],
    ok = filelib:ensure_dir("public/fonts/"),
    [ok = file:write_file(filename:join("public/fonts", File), Data)
        || {File, Data, _} <- Fonts],
    Faces = iolist_to_binary([<<"\n">>, [Face || {_, _, Face} <- Fonts]]),
    case binary:match(Styles, Faces) of
        nomatch -> ok = file:write_file(Css, Faces, [append]);
        _ -> ok
    end,
    io:format("Installed Equity A with Erlang/OTP ~s~n", [erlang:system_info(otp_release)]).

font(Name, Weight, Style) ->
    Key = "EQUITY_" ++ string:uppercase(Name) ++ "_BASE64",
    File = "equity_a_" ++ Name ++ ".woff2",
    Face = io_lib:format(
        "@font-face{font-family:\"Equity Web\";font-weight:~B;font-style:~s;"
        "font-display:swap;src:url(\"/fonts/~s\") format(\"woff2\")}~n",
        [Weight, Style, File]),
    {File, decode(Key, os:getenv(Key)), Face}.

decode(Key, false) ->
    fail(Key, "missing variable");
decode(Key, Encoded) ->
    try base64:decode(Encoded) of
        <<"wOF2", _:32, Size:32, _/binary>> = Data when Size =:= byte_size(Data), Size >= 48 ->
            Data;
        _ -> fail(Key, "invalid WOFF2 header or length")
    catch
        error:_ -> fail(Key, "invalid Base64")
    end.

fail(Key, Reason) ->
    io:format(standard_error, "~s: ~s~n", [Key, Reason]),
    halt(1).
