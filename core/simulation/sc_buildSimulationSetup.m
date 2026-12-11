function setup = sc_buildSimulationSetup(expFolder, analysisName)
%SC_BUILDSIMULATIONSETUP Build an explicit ASCT simulation setup.
%
% Public callers do not need scansim or any caller-workspace variables.

arguments
    expFolder (1,1) string
    analysisName (1,1) string = "baseline"
end

assert(isfolder(expFolder), ...
    'ASCT:Simulation:MissingFolder', ...
    'Simulation folder does not exist: %s',expFolder);

% Local compatibility shim ONLY for the historical ExSetup code below.
% It never leaves this function.
scansim = struct();

scansim.simFolder = char(expFolder);
scansim.conName = char(analysisName);

scansim.iter = 1;
scansim.scan = 0;
scansim.scanval = 0;
scansim.name = char(analysisName);
scansim.table = 0;


% ATLANTIS CONNECTIVITY TOOLBOX

%% RUN CONTROL 

begId = 1;  %specify first subject index 
endId = 1;  %specify the last subject index
% when commented, all subjects are analyzed. as we have only one 'subject' in this simulation, this is not relevant

% 0  - raw file read and preproc
% 1  - segmentation
% 2  - artifact rejection
% 3  - ICA1 decomposition
% 4  - ICA1 artifact rejection
% 5  - ICA2 decomposition
% 6  - ICA2 classification
% 7  - realignment
% 8  - source/head models and localization
% 9  - reconstruct ROI s1ignals
% 10 - connectivity estimation
% 11 - connectivity statistics

rc.load = 0;  % start from stage
rc.stop = 11;  % stop at stage  
%in  case of itab-sim format, steps 3 and 4 are autamatically skipped and step 11 does not apply

rc.scan=1;
rc.useParallel = 0;   % max number of parallel workers. zero to disable parallel processing
rc.saveCompress = 0;

%% LOADING

rc.expFolder = scansim.simFolder;     % main exp folder. everything will be saved within this direstory. change to reflect your location
rc.analysisName= scansim.conName;

rc.dataFormat = 'itab-sim';                             %available formats: 'itab' 'ctf' (MEG) 'bdf' 'eeglab' (EEG) 'itab-sim' (MEG simulation which reads prepared data)
rc.dataRawFolder = '0_SIMSTUFF';                             % raw data folder
rc.mriRawFolder = '0_mri';                              % dir for T1 scans. leave empty if MNI template is used instead of individual scans. 
rc.mriExt = 'nii';                                      % format of T1 data
rc.mriCoordsys = 'itab';                                % coordsys of MRI scans realignment. leave 'itab' which is equal to RAS

%% STUDY DESIGN

%recodeFn = 'Recoding_Flanker';  %provide trigger recoding function if necessary or comment to ignore

% design and conditions / triggers are provided below. leave unchanged for ITAB simulations
design.COND(1).name = {'VOID'}; 
design.COND(1).trig = { {1}}; %%% put '1' for itab-sim RS data

design.idPosStart = 1;        % filename character index for subjects' id
design.idPosEnd   = 13;

DC=1;   % DC stands for DATA CONFIG. used for further statistical tests. leave unchanged for simulation data (no stats required)
design.DC(DC).COND(1) = {'VOID'};

%% PREPROCESSING   %%%

chan.sensMatFile = 'grad_153.mat';
chan.elcFile = 'standard_itab.elc';  

%chan.ref = [44 45];          %ref channels during EEG import (typicall LM). AVG is further forced to enable source reconstruction
chan.meeg = [1:148];                % specify EEG/MEG channels 
chan.elec = [168 169 171 172 173];  % electric channels
chan.eog = [];                      % EOG channels for EEG (usually a subset of meeg channels)

filter.HPfreq = 2; %2;              % high pass frequency
filter.HPtype = 'firws';            % hp filter type
filter.HPord   = 6766;              % hp filter order (3.3*fs/trans_width[Hz])
filter.LPfreq = 48;                % lp frequency
filter.LPtype  = 'firws';           % lp filter type
filter.LPord   = 1000;              % lp filter order   
filter.plotResp   = 'no';           % specify where you want to see filer response ('yes') or 'no'
filter.resampleTo = 128;             % specify new sampling rate at preprocessing. 0 means no resampling

%% SEGMENTATION

seg.studyType = 'RS';      % either 'ER' for event related; 'RS' for resting state
seg.prestim = 0;           % pre-stimulus period for epoching
seg.poststim = 2;          % post-stimulus period for epoching
seg.baseline = 0;           % baseline correction (from base_line to zero)
seg.demean = 'Y';           % recommended for ica. ovverrides baseline correction
seg.rsSegm = 4;            % length of RS for dummy segmenting in sec (required for AR) [RS only]
    
%% ARTIFACT REJECTION  / ICA
% NOTE: tor simulation, thresholds are set very high to practically disable AR
    
% preliminary channel screening 
    ar.chIQR = 1000; % iqr threshold for chan rejection. 
    ar.chRmLimit = 10; % sets max number of channels that can be removed from the DS. if exceeded, whole DS is removed   
    ar.ch_worst_half = 0;
% trial variance
    ar.varIQR = 10;
% trial range
    ar.rangeThr = 10^6; 
% muscle  
    ar.muscHP = 34; % low freq window for muscle detection
    ar.muscLP = 64; % high freq window for muscle rejection
    ar.muscThr = 118; % default 18 / muscle z-value (converted threshold) // this value should be adjusted for given m_lp and m_hp filter specification respectively
    
% IC artifacts rejection using  ica.
% NOTE: ica. is disabled for simulation data
ar.ica_topoZThr = 7;             % sensor rejection that deviate significantly based on topography
ar.ica_singleicZthe = 18;     % trial rejection based on z-scores of individual IC
ar.ica_multiicZThr = 7;    % trial rejection based on z-scores of multiple IC simultaneously 
ar.ica_multiicZCnt = 6;   % trial rejection based on z-scores of multiple IC simultaneously - no of IC that exceed ar.ica_multiicZThr

ica.ICA1_IC2screen = 16;       % max no of ICs to screen by ica.. set to 0 for all (default)
ica.ICA2_ic_to_include = 16;       % max no of ICs to screen/classify by ica.. set to 0 for all (default)

ica.approach = 'defl';         % defl: deflation of dimensionality
ica.ICA1.epsilon = 0.000001;

ica.ICA1_nonlinearity = 'tanh';  
ica.ICA1_numIter = 0;
ica.ICA1_maxSteps = 200;

ica.ICA2_numIter = 1;
ica.ICA2_maxSteps = 300; 
ica.ICA2_nonlinearity = 'pow3';
ica.ICA2_classModel = 'classification_models_MEG_ER_elec.mat';
                      
%%  LOCALIZATION
loc.norm = 'cov';       % lambda | cov (default)
loc.lambda = 0.1;       % ignored if loc.norm = cov. instaad, lambda is estimated based on noise level
loc.noiseLev = 6;       % bdf = 1.5; itab = 6, ctf = 1, urbana = ?
loc.method = 'mne';   
loc.recon = 'pca';
loc.depthWeight = 0.5;    % 0 for disable, a number for depth weightning parameter
loc.force_lf = 1;           % force recalculation of the leadfield
 
%% CONNECTIVITY  

con.conName = '';
con.mvarOrd = 7;               % MVAR model order
con.norm1 = 1;              % variance divide
con.chanSel = '1-';         % ROIs to include: '1-' fo all; ex: '1,2,4,5' for selection
con.winlen =  [];           % for sDTF (short-time sliding window analysis). [] to disable 
con.winshf =  0;            % for sDTF. window shift. 0 to disable
con.winnum = 1;             % for sDTF. no of windows 
con.useRange = false;       % cut range from predefined trials (for ER study)
con.timeRangeStart = 0;     % range start [s]
con.timeRangeEnd = 0;       % range end [s]
con.decimate = 0;           %decrease sampling freq before conn calculations 

%% STAT
con.subTitle = {'widefreq'};      % subirectory to save statistics (for forking STAT analysis with different settings)
con.freqRange = {[5 40]};        % freq win in Hz
con.pThresh = {0.001};           % p threshold
con.oneTailed = false;          % divides p-values from 2-tailed test by 2
con.contrast2test = {1,2};   % DC to be contrasted. 
con.testType = 'within';        % current contrast within | between
con.iqr = {3};                    % remove extremes before stat based on IQR
con.basenum = 100;
con.bootpool = 73;
con.bootnum = 20;


% WHAT TO CALCULATE/SAVE
con.sDTF   = 1;
con.sNDTF  = 1;
con.sSpect = 0;
con.sCohs  = 0;
con.sdDTF  = 0;
con.sPDC   = 1;
con.sffDTF = 1;
con.sAR    = 0;
con.baseln = 0;       % STAT estimate baseline
con.bootst = 0;       % STAT bootstrap
con.savefigs = 1;     %multar savefigs

% SIM
sim.setallICasbrain = 0;
sim.output_scaling = 1;
sim.stats = 1; % run simulation stats
% sim.plev = 0.999; 


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

tic

% =====================================================================
% Canonical ScenarioConfig simulation runtime policy.
% This is the single place overriding historical scan-loop behaviour.
% =====================================================================

rc.expFolder = char(expFolder);
rc.analysisName = char(analysisName);

rc.dataRawFolder = '0_SIMSTUFF';

rc.load = 0;
rc.stop = 10;

rc.scan = 0;
rc.useParallel = 0;

rc.mriRawFolder = '0_mri';
rc.simMri = 'mrtlne88_0101';

rc.simStats = 0;

chan.sensMatFile = 'use_header';

roiFile = fullfile( ...
    rc.expFolder, ...
    '0_SIMSTUFF', ...
    'loc_roi.mat');

assert(isfile(roiFile), ...
    'ASCT:Simulation:MissingROIFile', ...
    'Missing generated ROI definition: %s',roiFile);

roiData = load(roiFile);

assert(isfield(roiData,'loc') && ...
       isfield(roiData.loc,'ROI'), ...
    'ASCT:Simulation:InvalidROIFile', ...
    'loc_roi.mat does not contain loc.ROI');

loc.ROI = roiData.loc.ROI;

if exist('sim','var')
    sim.stats = 0;
end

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

if exist('begId','var')
    setup.begId = begId;
else
    setup.begId = 1;
end

if exist('endId','var')
    setup.endId = endId;
else
    setup.endId = setup.begId;
end

if exist('DC','var')
    setup.DC = DC;
end

if exist('sim','var')
    setup.sim = sim;
end

if exist('simul','var')
    setup.simul = simul;
end

end
