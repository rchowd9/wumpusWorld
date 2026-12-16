:- module(world, [
    grid_size/1,
    wumpus_location/1,
    gold_location/1,
    pit_location/1,
    adjacent/2,
    stench/1,
    breeze/1,
    glitter/1
]).

% Grid boundaries (4x4 standard)
grid_size(4).

% Static Environment Layout (X, Y) coordinates
wumpus_location([1, 3]).
gold_location([2, 3]).
pit_location([3, 1]).
pit_location([3, 3]).
pit_location([4, 4]).

% Orthogonal adjacency within grid bounds
adjacent([X, Y], [NX, Y]) :-
    grid_size(Max),
    (NX is X + 1 ; NX is X - 1),
    NX >= 1, NX =< Max.
adjacent([X, Y], [X, NY]) :-
    grid_size(Max),
    (NY is Y + 1 ; NY is Y - 1),
    NY >= 1, NY =< Max.

% Sensory Percepts
stench(Loc) :-
    wumpus_location(WLoc),
    adjacent(Loc, WLoc).

breeze(Loc) :-
    pit_location(PLoc),
    adjacent(Loc, PLoc).

glitter(Loc) :-
    gold_location(Loc).