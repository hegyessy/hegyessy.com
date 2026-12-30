-module(homepage_tests).
-include_lib("eunit/include/eunit.hrl").

pages_test() ->
    App = zev:compile(homepage, #{port => 0, request_log => false}),
    Home = get_page(App, ~"/", 200),
    ?assertNotEqual(nomatch, binary:match(Home, ~"<title>Jason Hegyessy | Software Designer</title>")),
    ?assertNotEqual(nomatch, binary:match(Home, ~"href=\"/static/built/tailwind.css\"")),
    ?assertNotEqual(nomatch, binary:match(Home, ~"<strong>Designer, SmartRecruiters</strong>")),

    Blog = get_page(App, ~"/blog", 200),
    ?assertNotEqual(nomatch, binary:match(Blog, ~"<title>Blog | Jason Hegyessy</title>")),
    ?assertMatch(#{status := 404}, zev_web:handle(App, zev_web:request(get, ~"/blog/nonexistent-post/"))),
    ?assertMatch(#{status := 404}, zev_web:handle(App, zev_web:request(get, ~"/work-history.json"))),

    Invite = get_page(App, ~"/rsvp", 200),
    ?assertNotEqual(nomatch, binary:match(Invite, ~"<title>I miss you. Come drink wine with me.</title>")),
    ?assertEqual(3, length(binary:matches(Invite, ~"<details>"))),
    ?assertNotEqual(nomatch, binary:match(Invite, ~"src=\"/ht.png\"")),

    Missing = get_page(App, ~"/missing", 404),
    ?assertNotEqual(nomatch, binary:match(Missing, ~">Go back home</a>")),
    ?assertMatch(#{status := 405, headers := #{~"allow" := _}},
                 zev_web:handle(App, zev_web:request(post, ~"/rsvp"))),
    ?assertMatch(#{status := 200, headers := #{~"content-type" := ~"image/png"}},
                 zev_web:handle(App, zev_web:request(get, ~"/ht.png"))).

get_page(App, Path, Status) ->
    #{status := Status, body := Body, headers := #{~"content-type" := ~"text/html; charset=utf-8"}} =
        zev_web:handle(App, zev_web:request(get, Path)),
    iolist_to_binary(Body).
