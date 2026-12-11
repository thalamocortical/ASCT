function scenario = S202()
%S202 Demo: two directed interactions.

scenario = S033();

scenario.id = "S202";
scenario.name = "Demo: two directed interactions";

scenario.connectivity.edges = [
    1 2 50 0.1
    3 4 30 0.1
];

scenario.noise.parcelPercent = 0;
scenario.noise.residualPercent = 0;
scenario.noise.residualShuffle = 1;
scenario.noise.whitePercent = 0;
scenario.noise.gaussianPercent = 0;

% Same seed across S201-S203: isolate topology changes.
scenario.random.seed = 201;

end
