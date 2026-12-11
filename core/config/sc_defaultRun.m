function run = sc_defaultRun()

run = struct();

run.id = "default";

run.pipeline = struct();
run.pipeline.startStage = 0;
run.pipeline.endStage = 11;
run.pipeline.stages = "auto";

run.execution = struct();
run.execution.parallel = false;
run.execution.maxWorkers = 1;
run.execution.dryRun = false;
run.execution.resume = true;
run.execution.retryFailed = false;

run.cache = struct();
run.cache.enabled = true;
run.cache.reuseSimulation = true;
run.cache.reuseLocalization = true;
run.cache.reuseReconstruction = true;

run.output = struct();
run.output.root = "./results";
run.output.saveManifest = true;
run.output.saveResolvedExperiment = true;
run.output.saveIntermediate = true;

run.validation = struct();
run.validation.strictArtifacts = false;
run.validation.strictLocalization = false;

run.environment = struct();
run.environment.fieldtripPath = "";
run.environment.repoRoot = "";

end
