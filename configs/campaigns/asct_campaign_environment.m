function paths = asct_campaign_environment(inputs,outputRoot)
%ASCT_CAMPAIGN_ENVIRONMENT Construct explicit campaign paths.
%
% Scientific configuration is independent of these paths.
% This function does not create directories or modify data.

assert(isstruct(inputs) && isscalar(inputs), ...
    'ASCT:Environment:InvalidInputs', ...
    'Provide a scalar input-path structure.');

required = {
    'originalSignals'
    'simTemplateDataset'
    'simulationAnatomyRoot'
    'fieldtrip'
};

paths = struct();

outputRoot = string(outputRoot);

assert(isscalar(outputRoot) && ...
    ~ismissing(outputRoot) && strlength(outputRoot)>0, ...
    'ASCT:Environment:InvalidOutputRoot', ...
    'Provide an output root.');

paths.scanRoot = fullfile(outputRoot,"SCANS");
paths.campaignRoot = fullfile(outputRoot,"CAMPAIGNS");
paths.archiveRoot = fullfile(outputRoot,"ARCHIVE");

for k = 1:numel(required)

    key = required{k};

    assert(isfield(inputs,key), ...
        'ASCT:Environment:MissingInput', ...
        'Missing environment field: %s',key);

    value = string(inputs.(key));

    assert(isscalar(value) && ...
        ~ismissing(value) && strlength(value)>0, ...
        'ASCT:Environment:InvalidInput', ...
        'Invalid environment field: %s',key);

    paths.(key) = value;

end

optional = {'icaClassificationModel', ...
            'icaClassificationSHA256'};

for k = 1:numel(optional)
    key = optional{k};
    if isfield(inputs,key)
        paths.(key) = string(inputs.(key));
    end
end

if isfield(inputs,'legacySimulationCode')
    paths.legacySimulationCode = ...
        string(inputs.legacySimulationCode);
end

end
