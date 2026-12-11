function scenario = S203()
%S203 Demo: reversed directed interactions.

scenario = S033();

scenario.id = "S203";
scenario.name = "Demo: reversed directed interactions";

scenario.connectivity.edges = [
    2 1 50 0.1
    4 3 30 0.1
];

scenario.noise.parcelPercent = 0;
scenario.noise.residualPercent = 0;
scenario.noise.residualShuffle = 1;
scenario.noise.whitePercent = 0;
scenario.noise.gaussianPercent = 0;

% Same seed across S201-S203: isolate topology changes.
scenario.random.seed = 201;

end
