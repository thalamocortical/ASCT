function sc_executeSetup(setup)
%SC_EXECUTESETUP Execute ordinary ASCT from an explicit setup struct.
%
% This function is the compatibility boundary with the historical
% script-based sc_initAnalysis pipeline.

required = { ...
    'rc', ...
    'chan', ...
    'filter', ...
    'seg', ...
    'ar', ...
    'ica', ...
    'loc', ...
    'con', ...
    'design'};

for k = 1:numel(required)

    assert(isfield(setup,required{k}), ...
        'ASCT:Runner:MissingSetupField', ...
        'setup.%s is required.', ...
        required{k});
end

rc = setup.rc;
chan = setup.chan;
filter = setup.filter;
seg = setup.seg;
ar = setup.ar;
ica = setup.ica;
loc = setup.loc;
con = setup.con;
design = setup.design;

% New API never uses historical scan-loop workspace state.
rc.scan = 0;

if isfield(setup,'begId')
    begId = setup.begId;
else
    begId = 1;
end

if isfield(setup,'endId')
    endId = setup.endId;
else
    endId = begId;
end

if isfield(setup,'DC')
    DC = setup.DC; %#ok<NASGU>
end

if isfield(setup,'sim')
    sim = setup.sim; %#ok<NASGU>
end

if isfield(setup,'simul')
    simul = setup.simul; %#ok<NASGU>
end

sc_initAnalysis

end
