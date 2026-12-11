function scenario = S101()
%S101 Four-ROI simulation with one directed interaction.

scenario = S033();

scenario.id = "S101";
scenario.name = "Four ROIs, one directed interaction";

scenario.connectivity.edges = [
    1 2 50 0.1
];

scenario.noise.parcelPercent = 0;
scenario.noise.residualPercent = 0;
scenario.noise.residualShuffle = 1;
scenario.noise.whitePercent = 0;
scenario.noise.gaussianPercent = 0;

scenario.random.seed = 101;

end
