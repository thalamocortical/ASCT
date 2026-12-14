function setup = sc_buildSimulationSetup(expFolder, analysisName, subject, anatomyRoot, templateDataset)
%SC_BUILDSIMULATIONSETUP Build an explicit ASCT setup for simulated MEG.
%
% This function replaces the historical workspace-driven simulation ExSetup.
% Every runtime dependency is represented by an argument or by a field in the
% returned setup structure; no scansim variable is required by the caller.

arguments
    expFolder (1,1) string
    analysisName (1,1) string = "baseline"
    subject (1,1) string = "mrtlne88_0101"
    anatomyRoot (1,1) string = ""
    templateDataset (1,1) string = ""
end

assert(isfolder(expFolder), ...
    'ASCT:Simulation:MissingFolder', ...
    'Simulation folder does not exist: %s', expFolder);

%% Run control

begId = 1;
endId = 1;

rc = struct();
rc.load = 0;
rc.stop = 10;
rc.scan = 0;
rc.useParallel = 0;
rc.saveCompress = 0;

%% Input and simulation model

rc.expFolder = char(expFolder);
rc.analysisName = char(analysisName);
rc.dataFormat = 'itab-sim';
rc.dataRawFolder = '0_SIMSTUFF';

% A non-empty mriRawFolder still tells legacy downstream code that an
% individual realistic model is used. Simulations do NOT read MRI data from
% this scenario-local folder; they resolve the prepared model through
% rc.simulationAnatomyRoot in sc_simulationAnatomyPath.
rc.mriRawFolder = '0_mri';
rc.simMri = char(subject);

if strlength(anatomyRoot) > 0
    rc.simulationAnatomyRoot = char(anatomyRoot);
end
if strlength(templateDataset) > 0
    rc.simTemplateDataset = char(templateDataset);
end

rc.simStats = 0;

%% Study design

design = struct();
design.COND(1).name = {'VOID'};
design.COND(1).trig = {{1}};
design.idPosStart = 1;
design.idPosEnd = strlength(subject);
design.DC(1).COND(1) = {'VOID'};
DC = 1; %#ok<NASGU>

%% Preprocessing

chan = struct();
chan.sensMatFile = 'use_header';
chan.elcFile = 'standard_itab.elc';
chan.meeg = 1:148;
chan.elec = [168 169 171 172 173];
chan.eog = [];

filter = struct();
filter.HPfreq = 2;
filter.HPtype = 'firws';
filter.HPord = 6766;
filter.LPfreq = 48;
filter.LPtype = 'firws';
filter.LPord = 1000;
filter.plotResp = 'no';
filter.resampleTo = 128;

%% Segmentation

seg = struct();
seg.studyType = 'RS';
seg.prestim = 0;
seg.poststim = 2;
seg.baseline = 0;
seg.demean = 'Y';
seg.rsSegm = 4;

%% Artifact rejection / ICA

ar = struct();
ar.chIQR = 1000;
ar.chRmLimit = 10;
ar.ch_worst_half = 0;
ar.varIQR = 10;
ar.rangeThr = 1e6;
ar.muscHP = 34;
ar.muscLP = 64;
ar.muscThr = 118;
ar.ica_topoZThr = 7;
ar.ica_singleicZthe = 18;
ar.ica_multiicZThr = 7;
ar.ica_multiicZCnt = 6;

ica = struct();
ica.ICA1_IC2screen = 16;
ica.ICA2_ic_to_include = 16;
ica.approach = 'defl';
ica.ICA1.epsilon = 1e-6;
ica.ICA1_nonlinearity = 'tanh';
ica.ICA1_numIter = 0;
ica.ICA1_maxSteps = 200;
ica.ICA2_numIter = 1;
ica.ICA2_maxSteps = 300;
ica.ICA2_nonlinearity = 'pow3';
ica.ICA2_classModel = 'classification_models_MEG_ER_elec.mat';

%% Localization

loc = struct();
loc.norm = 'cov';
loc.lambda = 0.1;
loc.noiseLev = 6;
loc.method = 'mne';
loc.recon = 'pca';
loc.depthWeight = 0.5;
loc.force_lf = 1;

roiFile = fullfile(expFolder, '0_SIMSTUFF', 'loc_roi.mat');
assert(isfile(roiFile), ...
    'ASCT:Simulation:MissingROIFile', ...
    'Missing generated ROI definition: %s', roiFile);

roiData = load(roiFile, 'loc');
assert(isfield(roiData,'loc') && isfield(roiData.loc,'ROI'), ...
    'ASCT:Simulation:InvalidROIFile', ...
    'loc_roi.mat does not contain loc.ROI');
loc.ROI = roiData.loc.ROI;

%% Connectivity

con = struct();
con.conName = '';
con.mvarOrd = 7;
con.norm1 = 1;
con.chanSel = '1-';
con.winlen = [];
con.winshf = 0;
con.winnum = 1;
con.useRange = false;
con.timeRangeStart = 0;
con.timeRangeEnd = 0;
con.decimate = 0;

% Statistics defaults retained for compatibility, although the baseline
% campaign stops at STEP10.
con.subTitle = {'widefreq'};
con.freqRange = {[5 40]};
con.pThresh = {0.001};
con.oneTailed = false;
con.contrast2test = {1,2};
con.testType = 'within';
con.iqr = {3};
con.basenum = 100;
con.bootpool = 73;
con.bootnum = 20;

con.sDTF = 1;
con.sNDTF = 1;
con.sSpect = 0;
con.sCohs = 0;
con.sdDTF = 0;
con.sPDC = 1;
con.sffDTF = 1;
con.sAR = 0;
con.baseln = 0;
con.bootst = 0;
con.savefigs = 1;

%% Simulation flags

sim = struct();
sim.setallICasbrain = 0;
sim.output_scaling = 1;
sim.stats = 0;

%% Explicit setup object

setup = struct();
setup.rc = rc;
setup.chan = chan;
setup.filter = filter;
setup.seg = seg;
setup.ar = ar;
setup.ica = ica;
setup.loc = loc;
setup.con = con;
setup.design = design;
setup.begId = begId;
setup.endId = endId;
setup.DC = DC;
setup.sim = sim;
end
