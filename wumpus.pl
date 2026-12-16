:- use_module(world).
:- use_module(agent).

init_game :-
    init_agent,
    writeln('Game initialized at [1, 1] facing east.').