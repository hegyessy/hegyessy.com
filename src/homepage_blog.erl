-module(homepage_blog).
-behaviour(zev_page).
-export([get/1, render/1]).

get(Ctx) ->
    {ok, #{data := Posts}} = zev_content:list(Ctx, posts, #{limit => 100}),
    {render, #{title => ~"Blog | Jason Hegyessy", posts => Posts}}.

render(Ctx) ->
    zev_view:template(Ctx, ~"blog").
