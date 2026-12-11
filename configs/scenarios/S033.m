function scenario = S033()

scenario = sc_defaultScenario();

scenario.enabled = true;
scenario.id = "S033";
scenario.name = "Two directed connections";

scenario.roi.mode = "explicit";
scenario.roi.radiusMm = 10;

scenario.roi.items = [
    struct("id",1,"name","LMPFC","pos",[-8 48 6])
    struct("id",2,"name","LAG","pos",[-44 -68 38])
    struct("id",3,"name","RAG","pos",[52 -56 30])
    struct("id",4,"name","PCC","pos",[-8 -52 30])
];

scenario.connectivity.edges = [
    struct("from",1,"to",2,"delayMs",50,"weight",0.1)
    struct("from",3,"to",4,"delayMs",30,"weight",0.1)
];

scenario.signal.source = "sara_realistic";
scenario.signal.baseConnectivity = "shuffled";
scenario.signal.fs = 1024;

scenario.noise.sensor.residual.enabled = true;
scenario.noise.sensor.residual.level = 5;
scenario.noise.sensor.residual.shuffleMode = 1;

scenario.forward.subject = "mrtlne88_0101";
scenario.forward.sourceModel = "individual";
scenario.forward.headModel = "individual";

scenario.random.seed = 33;

end
