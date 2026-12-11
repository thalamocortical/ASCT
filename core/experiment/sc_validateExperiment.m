function sc_validateExperiment(exp)

assert(isfield(exp,"scenario"), "Missing scenario");
assert(isfield(exp,"analysis"), "Missing analysis");
assert(isfield(exp,"run"), "Missing run");

if exp.scenario.enabled
    assert(isfield(exp.scenario,"roi"), "Scenario has no ROI definition");
    assert(isfield(exp.scenario,"connectivity"), "Scenario has no connectivity definition");
end

disp("Experiment configuration valid.");

end
