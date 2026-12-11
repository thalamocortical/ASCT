function scenario = S102()
%S102 Four-ROI simulation with two directed interactions.

scenario = S033();

scenario.id = "S102";
scenario.name = "Four ROIs, two directed interactions";

scenario.connectivity.edges = [
    1 2 50 0.1
    3 4 30 0.1
];

scenario.noise.parcelPercent = 0;
scenario.noise.residualPercent = 0;
scenario.noise.residualShuffle = 1;
scenario.noise.whitePercent = 0;
scenario.noise.gaussianPercent = 0;

scenario.random.seed = 102;

end
