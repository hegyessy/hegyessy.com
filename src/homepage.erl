-module(homepage).
-behaviour(zev_app).
-export([routes/0, config/0]).

routes() ->
    Jobs = zev:json_file(homepage, ~"work-history.json"),
    [
        zev:get(~"/", ~"home", fun(Ctx) ->
            {ok, #{data := Posts}} = zev_content:list(Ctx, posts, #{limit => 1}),
            #{title => ~"Jason Hegyessy | Software Designer",
              jobs => Jobs, has_posts => Posts =/= []}
        end),
        zev:get(~"/rsvp", ~"rsvp", #{title => ~"I miss you. Come drink wine with me."})
    ].

config() ->
    #{
        views => #{layout => ~"layouts/site"},
        error_handler => #{404 => ~"404"},
        content => #{posts => #{
            directory => ~"priv/content/posts",
            path => ~"/blog/:slug",
            index => homepage_blog,
            layout => ~"layouts/site"
        }}
    }.
