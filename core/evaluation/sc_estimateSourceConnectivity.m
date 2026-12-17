function [SRC,Q,meta] = sc_estimateSourceConnectivity( ...
    sourceFile,roiFile,icaFile,referenceFile,outDir,fsSource)
% Estimate SRC using the effective reconstructed-signal settings.
%
% Currently supported: continuous ITAB simulation, one condition,
% integer downsampling ratio and contiguous ICA2 trials.
%
% Identical filtering and original sample provenance are not yet
% independently established.

assert(isfolder(outDir));
assert(~isfile(fullfile(outDir,'SRC_mltout.mat')));

R = load(referenceFile,'mv','NDTF');
S = load(sourceFile,'srcsig');
L = load(roiFile,'loc');
I = load(icaFile,'data_ica2');

mv = R.mv;
d = I.data_ica2;

roi = string({L.loc.ROI.name});
src = double(S.srcsig);

assert(size(src,1)==numel(roi));
assert(all(isfinite(src(:))));

for k = 1:numel(roi)
    assert(isequaln(src(k,:)', ...
        double(L.loc.ROI(k).sigpc(:))));
end

assert(mv.fsamp==d.fsample);

ratio = fsSource/mv.fsamp;

assert(ratio>=1 && ratio==round(ratio));

nTrials = numel(d.trial);
trialLength = mv.recl;

assert(nTrials>0);
assert(all(d.trialinfo(:,1)==1));
assert(all(cellfun(@(x)size(x,2),d.trial)==trialLength));

expected = [(0:nTrials-1)'*trialLength+1, ...
            (1:nTrials)'*trialLength];

assert(isequal(d.sampleinfo,expected), ...
    'ASCT:Spectral:UnsupportedTrialLayout', ...
    'Non-contiguous trial layout requires explicit alignment.');

if ~isempty(mv.ntrls)
    assert(mv.ntrls==nTrials);
end

mv.ntrls = nTrials;

nRequired = nTrials*trialLength;

mltin = zeros(size(src,1),nRequired);

for k = 1:size(src,1)

    if ratio>1
        z = decimate(src(k,:),ratio);
    else
        z = src(k,:);
    end

    assert(numel(z)>=nRequired);

    mltin(k,:) = z(1:nRequired);

end

% Explicit initialization of MMULTAR globals.
repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

startupFile = fullfile(repo,'core','MNE_functions', ...
    'templates','multar_startup.mat');

assert(isfile(startupFile));

localInitialize(startupFile,size(R.NDTF,3));

assert(startsWith(string(which('multar1m')), ...
    string(repo)+filesep));

inputFile = char(fullfile(outDir,'SRC_mltin.mat'));

save(inputFile,'mltin');

mv.fname = char(inputFile);
assert(isrow(mv.fname));
mv.visible_fig = 'off';
mv.savefigs = 0;

multar1m(mv);

outputFile = fullfile(outDir,'SRC_mltout.mat');
nativeFile = [inputFile '_mout.mat'];

if ~isfile(outputFile) && isfile(nativeFile)
    copyfile(nativeFile,outputFile);
end

assert(isfile(outputFile));

Q = load(outputFile);
SRC = double(Q.NDTF);

assert(isequal(size(SRC),size(R.NDTF)));
assert(all(isfinite(SRC(:))));

meta = struct();

meta.roi = roi;
meta.fsSource = fsSource;
meta.fsTarget = mv.fsamp;
meta.sampleinfo = d.sampleinfo;
meta.nTrials = nTrials;
meta.trialLength = trialLength;

meta.frequencyHz = linspace( ...
    mv.fstart,mv.fend,size(SRC,3));

meta.sampleInfoVerified = true;
meta.trialAlignmentVerified = false;
meta.filterAlignmentVerified = false;

meta.sourcePreparation = ...
    "Legacy decimation and contiguous prefix";

meta.sourceFile = string(sourceFile);
meta.referenceFile = string(referenceFile);
meta.startupFile = string(startupFile);
meta.outputFile = string(outputFile);

save(fullfile(outDir,'source_metadata.mat'),'meta','mv');

end

function localInitialize(startupFile,nFreq)

global FRQPMAX FVL FVS

load(startupFile);

assert(isscalar(FRQPMAX));
assert(FRQPMAX==nFreq);

end
