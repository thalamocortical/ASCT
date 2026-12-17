function paths = asct_fossil_environment(outputRoot)
%ASCT_FOSSIL_ENVIRONMENT Environment profile for fossil.
%
% Without arguments, preserve the historical demo paths.
% Provide outputRoot to isolate a user's campaign outputs.

if nargin < 1
    outputRoot = "/mnt/devv/Exp/SIM/ITAB-sim-scan";
end

inputs = struct();

inputs.originalSignals = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_raw/original_signals.mat";

inputs.simTemplateDataset = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_raw/mrtlne88_0101.raw";

inputs.simulationAnatomyRoot = ...
    "/mnt/devv/Exp/SIM/ITAB-sim/0_mri";

inputs.fieldtrip = ...
    "/opt/MATbox/fieldtrip";

inputs.icaClassificationModel = ...
    "/mnt/devv/ASCT/core/class_models/classification_models_MEG_ER_elec.mat";

inputs.icaClassificationSHA256 = ...
    "148ed38ee3354b40ee069431de5f4524bedd8dc13a2658987c97a0aea699c07f";

paths = asct_campaign_environment(inputs,outputRoot);

end
