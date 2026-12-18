function paths = asct_portable_environment()
%ASCT_PORTABLE_ENVIRONMENT Explicit environment for portable campaigns.
%
% All machine-specific paths are supplied through environment variables.
% This function does not create directories or modify input resources.

inputs = struct();

inputs.originalSignals = ...
    requiredEnv('ASCT_ORIGINAL_SIGNALS');

inputs.simTemplateDataset = ...
    requiredEnv('ASCT_TEMPLATE_DATASET');

inputs.simulationAnatomyRoot = ...
    requiredEnv('ASCT_ANATOMY_ROOT');

inputs.fieldtrip = ...
    requiredEnv('ASCT_FIELDTRIP_ROOT');

inputs.icaClassificationModel = ...
    requiredEnv('ASCT_ICA_MODEL');

inputs.icaClassificationSHA256 = ...
    lower(requiredEnv('ASCT_ICA_SHA256'));

assert(~isempty(regexp( ...
    char(inputs.icaClassificationSHA256), ...
    '^[0-9a-f]{64}$','once')), ...
    'ASCT:Portable:InvalidModelHash', ...
    'ASCT_ICA_SHA256 must contain 64 hexadecimal characters.');

outputRoot = requiredEnv('ASCT_OUTPUT_ROOT');

paths = asct_campaign_environment(inputs,outputRoot);

end

function value = requiredEnv(name)

value = string(getenv(name));

assert(strlength(strtrim(value))>0, ...
    'ASCT:Portable:MissingEnvironmentVariable', ...
    'Required environment variable is missing: %s',name);

end
