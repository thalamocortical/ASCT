function analysis = sc_analysisFromAsctSetup(baseSetup)
%SC_ANALYSISFROMASCTSETUP Extract effective analysis baseline from ASCT setup.
%
% Converts legacy ExSetup fields into the analysis schema used by
% MultiverseConfig and ResolvedExperiment.
%
% The returned values describe the effective analysis actually executed by
% ASCT, including selected defaults normally supplied by sc_initAnalysis.

assert(isstruct(baseSetup), ...
    "ASCT:Experiment:InvalidBaseSetup", ...
    "baseSetup must be a struct.");

required = ["filter","loc","con"];

for k = 1:numel(required)
    assert(isfield(baseSetup,required(k)), ...
        "ASCT:Experiment:MissingBaseSetupField", ...
        "baseSetup is missing field '%s'.",required(k));
end

analysis = struct();

%% Preprocessing

analysis.preprocessing = struct();

if isfield(baseSetup.filter,'HPfreq') && ...
        isfield(baseSetup.filter,'LPfreq')

    analysis.preprocessing.bandHz = [ ...
        baseSetup.filter.HPfreq ...
        baseSetup.filter.LPfreq ...
    ];
else
    analysis.preprocessing.bandHz = [];
end

if isfield(baseSetup.filter,'resampleTo')
    analysis.preprocessing.resampleTo = ...
        baseSetup.filter.resampleTo;
else
    analysis.preprocessing.resampleTo = [];
end

%% Localization

analysis.localization = struct();

assert(isfield(baseSetup.loc,'norm'), ...
    "ASCT:Experiment:MissingLocalizationNorm", ...
    "baseSetup.loc.norm is required.");

analysis.localization.norm = ...
    string(baseSetup.loc.norm);

if isfield(baseSetup.loc,'lambda')
    analysis.localization.lambda = ...
        baseSetup.loc.lambda;
else
    analysis.localization.lambda = [];
end

assert(isfield(baseSetup.loc,'noiseLev'), ...
    "ASCT:Experiment:MissingNoiseLevel", ...
    "baseSetup.loc.noiseLev is required.");

analysis.localization.noiseLev = ...
    baseSetup.loc.noiseLev;

% Effective ASCT default from sc_initAnalysis.
if isfield(baseSetup.loc,'depthWeight')
    analysis.localization.depthWeight = ...
        baseSetup.loc.depthWeight;
else
    analysis.localization.depthWeight = 0.5;
end

%% Reconstruction

analysis.reconstruction = struct();

% Effective ASCT default from sc_initAnalysis.
if isfield(baseSetup.loc,'recon')
    analysis.reconstruction.method = ...
        string(baseSetup.loc.recon);
else
    analysis.reconstruction.method = "pca";
end

%% Connectivity

analysis.connectivity = struct();

assert(isfield(baseSetup.con,'mvarOrd'), ...
    "ASCT:Experiment:MissingMvarOrder", ...
    "baseSetup.con.mvarOrd is required.");

analysis.connectivity.mvarOrd = ...
    baseSetup.con.mvarOrd;

% Effective ASCT default from sc_initAnalysis:
%   if ~isfield(con,'varNorm'); con.varNorm = 1; end
if isfield(baseSetup.con,'varNorm')
    analysis.connectivity.varNorm = ...
        logical(baseSetup.con.varNorm);
else
    analysis.connectivity.varNorm = true;
end

% Effective multiverse/connectivity default.
if isfield(baseSetup.con,'removeERP')
    analysis.connectivity.removeERP = ...
        logical(baseSetup.con.removeERP);
else
    analysis.connectivity.removeERP = false;
end

assert(isfield(baseSetup.con,'chanSel'), ...
    "ASCT:Experiment:MissingChannelSelection", ...
    "baseSetup.con.chanSel is required.");

analysis.connectivity.chanSel = ...
    string(baseSetup.con.chanSel);

end
