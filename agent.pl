:- module(agent, [
    init_agent/0,
    perceive/1,
    turn_left/0,
    turn_right/0,
    move_forward/0,
    grab/0,
    shoot/0,
    check_status/0,
    inferred_safe/1,
    possible_pit/1,
    possible_wumpus/1,
    safe_unvisited_moves/1,
    agent_location/1,
    agent_orientation/1,
    agent_arrows/1,
    agent_gold/1,
    wumpus_alive/0,
    visited/1,
    safe/1
]).

:- use_module(world).

:- dynamic([
    agent_location/1,
    agent_orientation/1,
    agent_arrows/1,
    agent_gold/1,
    wumpus_alive/0,
    visited/1,
    safe/1
]).

init_agent :-
    retractall(agent_location(_)),
    retractall(agent_orientation(_)),
    retractall(agent_arrows(_)),
    retractall(agent_gold(_)),
    retractall(wumpus_alive),
    retractall(visited(_)),
    retractall(safe(_)),
    assert(agent_location([1, 1])),
    assert(agent_orientation(east)),
    assert(agent_arrows(1)),
    assert(agent_gold(0)),
    assert(wumpus_alive),
    assert(visited([1, 1])),
    assert(safe([1, 1])).

% Query all current percepts at agent's location
perceive(Percepts) :-
    agent_location(Loc),
    (stench(Loc)  -> S = stench  ; S = no_stench),
    (breeze(Loc)  -> B = breeze  ; B = no_breeze),
    (glitter(Loc) -> G = glitter ; G = no_glitter),
    Percepts = [S, B, G].

% Turning
turn_left :-
    retract(agent_orientation(Dir)),
    next_left(Dir, NewDir),
    assert(agent_orientation(NewDir)),
    format('Turned left. Now facing ~w.~n', [NewDir]).

next_left(east, north).
next_left(north, west).
next_left(west, south).
next_left(south, east).

turn_right :-
    retract(agent_orientation(Dir)),
    next_right(Dir, NewDir),
    assert(agent_orientation(NewDir)),
    format('Turned right. Now facing ~w.~n', [NewDir]).

next_right(east, south).
next_right(south, west).
next_right(west, north).
next_right(north, east).

% Moving Forward
move_forward :-
    agent_location([X, Y]),
    agent_orientation(Dir),
    step(Dir, [X, Y], [NX, NY]),
    grid_size(Max),
    (   NX >= 1, NX =< Max, NY >= 1, NY =< Max
    ->  retract(agent_location([X, Y])),
        assert(agent_location([NX, NY])),
        assertz(visited([NX, NY])),
        assertz(safe([NX, NY])),
        format('Moved to [~w, ~w].~n', [NX, NY]),
        check_status
    ;   writeln('Bump! Hit a wall.')
    ).

step(east,  [X, Y], [NX, Y]) :- NX is X + 1.
step(west,  [X, Y], [NX, Y]) :- NX is X - 1.
step(north, [X, Y], [X, NY]) :- NY is Y + 1.
step(south, [X, Y], [X, NY]) :- NY is Y - 1.

% Grabbing Gold
grab :-
    agent_location(Loc),
    gold_location(Loc),
    retract(agent_gold(0)),
    assert(agent_gold(1)),
    writeln('Grabbed the gold!').

% Shooting the Arrow
shoot :-
    agent_arrows(1),
    retract(agent_arrows(1)),
    assert(agent_arrows(0)),
    agent_location([AX, AY]),
    agent_orientation(Dir),
    wumpus_location([WX, WY]),
    (   in_line_of_fire(Dir, [AX, AY], [WX, WY]), wumpus_alive
    ->  retract(wumpus_alive),
        writeln('Scream! The Wumpus is dead.')
    ;   writeln('Arrow missed and hit a wall.')
    ).

in_line_of_fire(east,  [AX, Y], [WX, Y]) :- WX > AX.
in_line_of_fire(west,  [AX, Y], [WX, Y]) :- WX < AX.
in_line_of_fire(north, [X, AY], [X, WY]) :- WY > AY.
in_line_of_fire(south, [X, AY], [X, WY]) :- WY < AY.

% Check Win/Loss Conditions
check_status :-
    agent_location(Loc),
    (   pit_location(Loc)
    ->  writeln('You fell into a pit! Game over.')
    ;   wumpus_location(Loc), wumpus_alive
    ->  writeln('You were eaten by the Wumpus! Game over.')
    ;   Loc == [1, 1], agent_gold(1)
    ->  writeln('You escaped with the gold! You win!')
    ;   perceive(P),
        format('Percepts: ~w~n', [P])
    ).

% Logical Deduction (Knowledge Base Rules)
inferred_safe(Target) :-
    visited(VLoc),
    adjacent(VLoc, Target),
    \+ breeze(VLoc),
    ( \+ stench(VLoc) ; \+ wumpus_alive ).

possible_pit(Target) :-
    visited(VLoc),
    adjacent(VLoc, Target),
    breeze(VLoc),
    \+ safe(Target),
    \+ inferred_safe(Target).

possible_wumpus(Target) :-
    wumpus_alive,
    visited(VLoc),
    adjacent(VLoc, Target),
    stench(VLoc),
    \+ safe(Target),
    \+ inferred_safe(Target).

safe_unvisited_moves(Moves) :-
    setof(Target, (
        visited(VLoc),
        adjacent(VLoc, Target),
        \+ visited(Target),
        inferred_safe(Target)
    ), Moves).