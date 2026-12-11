function scenario = sc_defaultScenario()

scenario = struct();

scenario.enabled = false;
scenario.id = "default";
scenario.name = "Legacy singleverse";

scenario.roi = struct();
scenario.roi.mode = "legacy";
scenario.roi.radiusMm = [];
scenario.roi.items = struct([]);

scenario.connectivity = struct();
scenario.connectivity.edges = struct([]);

scenario.signal = struct();
scenario.signal.source = "legacy";
scenario.signal.baseConnectivity = "legacy";
scenario.signal.fs = [];

scenario.noise = struct();

scenario.noise.parcel.enabled = false;
scenario.noise.parcel.level = 0;

scenario.noise.sensor.white.enabled = false;
scenario.noise.sensor.white.level = 0;

scenario.noise.sensor.gaussian.enabled = false;
scenario.noise.sensor.gaussian.level = 0;

scenario.noise.sensor.residual.enabled = false;
scenario.noise.sensor.residual.level = 0;
scenario.noise.sensor.residual.shuffleMode = 0;

scenario.forward = struct();
scenario.forward.subject = "";
scenario.forward.sourceModel = "legacy";
scenario.forward.headModel = "legacy";

scenario.random = struct();
scenario.random.seed = [];

end
