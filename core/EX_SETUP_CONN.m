%%% ATLANTIS PROCESSING PIPELINE 

clear all
% % % 
begId = 1;   %specify begining index 
endId = 1;  %specify end index


%% SINGLEVERSE / MULTIVERSE (optional)
% Your existing file paths, electrodes, ROIs, and analysis settings below
% stay unchanged. SINGLE uses the original ASCT call; MULTI runs variants
% using an existing singleverse analysis as the common data source.
multiverse.mode = 'multi';       % 'single' (default) or 'multi'
% multiverse.sourceAnalysis = 'ana1'; % folder containing completed upstream stages
multiverse.dryRun = true;        % preview first; set false to calculate
multiverse.maxRuns = 2;          % safety limit for number of combinations
% For real-data STEP10 + STEP11, enable the following after the first tests:
multiverse.runStatistics = true;  % false=STEP10 only; true=STEP10 followed by STEP11
multiverse.outputName = 'ana1_auto_alpha'; % new output prefix; keeps previous multiverse intact
% multiverse.fieldtripPath = '/path/to/fieldtrip'; % if FieldTrip is not on MATLAB path
% multiverse.statistics.freqRange = {[8 12]}; % test alpha only
% multiverse.statistics.subTitle = {'alpha'};
% multiverse.statistics.pThresh = {0.05};
% Example: only two STEP10 variants, based on the same reconstructed ROIs:
% multiverse.factors.con.varNorm = [0 1];
% Optional reuse, resume and validation:
% multiverse.cacheStages = true;
% multiverse.resume = true;
% multiverse.retryFailed = true; % only with resume=true
% multiverse.strictArtifacts = true;
% multiverse.strictLocalization = true;
multiverse.factors.filter.bandHz = {[2 48],[8 12]};
multiverse.allowOverwrite = 'false'
% Other examples (leave commented until you need them):
% multiverse.factors.con.mvarOrd = [5 7];
% multiverse.factors.con.removeERP = [false true];
% multiverse.factors.con.chanSel = {'1-3','1-5'};
% multiverse.factors.loc.depthWeight = [0.2 0.5]; % re-runs STEP8-10
% multiverse.factors.filter.HPfreq = [1 8]; % re-runs STEP0-10
% For real data no ground-truth F1 is assumed. Inspect connectivity output.

%%% LOADING

% Specify main data folder where the files of interest are located
rc.expFolder = '/mnt/devv/Exp/sample-tdcs/';
rc.analysisName = 'ana1';   %fixation cross bef images
rc.dataFormat = 'bdf';  % bdf ctf itab
rc.dataRawFolder = '0_bdf';
rc.mriRawFolder = ''; %'0_mri';
% rc.mriExt = 'nii.gz';
% rc.mriCoordsys = 'ras';

rc.useParallel = 0;   % max number of parallel woorkers. use zero for disabling parallel processing

%%% SCRIPT RUN CONTROL

% 0  - raw file read and preproc
% 1  - segmentation
% 2  - artifact rejection
% 3  - ICA1 decomposition
% 4  - ICA1 artifact rejection
% 5  - ICA2 decomposition
% 6  - IC classification
% 7  - realignment/headmodel/sourcemodel
% 8  - leadfield/localization
% 9  - reconstruct ROI signals
% 10 - connectivity estimation
% 11 - connectivity statistics

rc.load = 0;  % start from stage
rc.stop = 1; % stop at stage

%%% PREPROCESSING   %%%
% 
% chan.sensMatFile = 'elec_1020.mat';
% chan.elcFile = 'biosemi64.elc';

chan.ref = [71,72];
chan.meeg = [1:64]; %here specify electric channels taht should be taken into account during ICA
chan.eog = [65:68];    
chan.elec = [65:69]; %65 - VEOG1, HEOG2, EX5(corrug)

%list of relevant triggers is specified below in the DESIGN section. In the case recoding is needed, please specify it just below   
% recodeFn = 'Recoding_TMS_ica.;  %provide trigger recoding function or comment to ignore
       
filter.HPfreq = 2; %sets up high pass frequency
filter.HPtype = 'firws'; %sets up hp filter type
filter.HPord   = 3380; %sets up hp filter order (3.3*fs/trans_width)
filter.LPfreq = 48; %sets up lp frequency
filter.LPtype  = 'firws'; %sets up lp filter type
filter.LPord   = 1126; %sets up lp filter order
filter.plotResp   = 'no'; %specify where you want to see filer response ('yes') or 'no'
filter.resampleTo = 256;

%%% SEGMENTATION

seg.studyType = 'ER'; % either 'ER' for event related; 'RS' for resting state
seg.prestim = 0; % pre-stimulus period for epoching
seg.poststim = 1.4; % post-stimulus period for epoching
seg.demean = 'Y'; % recommended for ica. ovverrides baseline correction
%rsSegments =   % length of RS for dummy segmenting (required for AR) [RS only]
%list of triggers is specified below in the design section         
    
%%% ARTIFACT REJECTION
    
% preliminary channel screening 
    ar.chIQR = 7;    % chan iqr threshold for rejection
    ar.chRmLimit = 8; % sets max number of channels that can be removed from the DS. if exceeded, whole DS is removed   
% trial variance
    ar.varIQR = 7;
% range
    ar.rangeThr = 300;
% parameters for MUSCLE 
    ar.muscHP = 35; % low freq window for muscle detection
    ar.muscLP = 47; % high freq window for muscle rejection
    ar.muscThr = 24; % muscle z-value (converted threshold) // this value should be adjusted for given m_lp and m_hp filter specification respectively
       
% ICA

ica.ICA1_ic2screen = 20;  %max no of ICs to screen by ica.. set to 0 for all (default)

ica.ica.method = 'fastica'; % 'gpuica' (Infomax) or 'binica' (Infomax) or 'runica' (more in sc_ft_componentanalysis help) %TBD:  I = Infomax (CPU), G = Infomax (GPU), F = Fastica.standard, D = Fastica.with deflation
ica.approach = 'defl';  %defl: deflation of dimensionality
ica.ica.epsilon = 0.000001;
ica.ica_nonlinearity = 'pow3';  
ica.num_ica_iter = 2;
ica.max_ica_steps = 100;

ica.num_ica_iter = 3;
ica.max_ica_steps = 200; 
ica.ica_nonlinearity = 'pow3';
ica.ICA1_classif_mode = 'full'; 
ica.EOGchan.include = 0;
ica.visualizeLim = 0; %hom many IC to plot (0 - no limit)
% ica.AR
ar.ica_topoZThr = 6; % sensor rejection that deviate significantly based on topography
ar.ica_singleicZthe = 25;  %trial rejection based on z-scores of individual IC
ar.ica_multiicZThr = 15;  %trial rejection based on z-scores of multiple IC simultaneously 
ar.ica_multiicZCnt = 6;  %trial rejection based on z-scores of multiple IC simultaneously - no of IC that exceed ar.ica_multiicZThr

   
%%%%%  DESIGN  %%%%%

% indexes of characters of the file name (used for coding indiv id, sesions and groups)   ZERO (0) if not applicable
design.idPosStart = 13;
design.idPosEnd = 14;
% design.grpPosStart = 0; 
% design.grpPosEnd = 0;
design.sesPosStart = 1; 
design.sesPosEnd = 2;
   
design.COND(1).name = {'NEUPIC-NOPRIMING', 'NEGPIC-CTRL', 'NEGPIC-NOPRIMING'}; 
design.COND(1).trig = { {91 92}, {95 96}, {97 98} };

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Below you specify Data Configuration, 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%  LOCALIZATION   %%%%%%
loc.norm = 'cov'; % lambda | cov (default)
loc.lambda = 3;
loc.noiseLev = 2;  %% bdf = 2 itab = 6, ctf = ???? 
loc.method = 'mne';   % mne loreta sloreta ....
loc.recon = 'pca';

loc.ROI(1).name = 'LVis'; 
loc.ROI(1).pos = [-11 -81 7];    

loc.ROI(2).name = 'RVis'; 
loc.ROI(2).pos = [11 -78 9];    

loc.ROI(3).name = 'LIPS';  % mostly for conn analysis
loc.ROI(3).pos = [-38 -48 44];  

loc.ROI(4).name = 'RIPS'; 
loc.ROI(4).pos = [32 -52 50];  

loc.ROI(5).name = 'dACC'; 
loc.ROI(5).pos = [-1 -10 46];  

loc.ROI(6).name = 'LaIfO';
loc.ROI(6).pos = [-35 14 5];   %mostly error monit but also sustained, part of the sustained task network with opercular (Dosenbach, Neuron 2006)

loc.ROI(7).name = 'RaIfO';
loc.ROI(7).pos = [36 16 4];  

loc.ROI(8).name = 'LDLPFC'; % task prepar and exec (no error control) MacDonald III, Cohen, Science 2000
loc.ROI(8).pos = [-43 18 29];  

loc.ROI(9).name = 'RDLPFC'; % mirror of LDL
loc.ROI(9).pos = [43 18 29];  

loc.ROI(10).name = 'LPrec';
loc.ROI(10).pos = [-2 -57 42];  % mostly for oscil analysis

loc.ROI(11).name = 'RPrec';
loc.ROI(11).pos = [3 -64 35];  

DC=1;  
design.DC(DC).name = {'NEUNS-NEU-allses'};
design.DC(DC).COND = {'NEUNS-NEU'};
design.DC(DC).SES = {''};
    
DC=2;
design.DC(DC).name = {'IMP-NEG-allses'};
design.DC(DC).COND = {'IMP-NEG'};
design.DC(DC).SES = {''};
    
DC=3;
design.DC(DC).name = {'NEUNS-NEG-allses'};
design.DC(DC).COND = {'NEUNS-NEG'};
design.DC(DC).SES = {''};

DC=4;  
design.DC(DC).name = {'NEUNS-NEU-SH'};
design.DC(DC).COND = {'NEUNS-NEU'};
design.DC(DC).SES = {'SH'};
    
DC=5;
design.DC(DC).name = {'IMP-NEG-SH'};
design.DC(DC).COND = {'IMP-NEG'};
design.DC(DC).SES = {'SH'};
    
DC=6;
design.DC(DC).name = {'NEUNS-NEG-SH'};
design.DC(DC).COND = {'NEUNS-NEG'};
design.DC(DC).SES = {'SH'};

DC=7;  
design.DC(DC).name = {'NEUNS-NEU-LA'};
design.DC(DC).COND = {'NEUNS-NEU'};
design.DC(DC).SES = {'LA'};

DC=8;
design.DC(DC).name = {'IMP-NEG-LA'};
design.DC(DC).COND = {'IMP-NEG'};
design.DC(DC).SES = {'LA'};
    
DC=9;
design.DC(DC).name = {'NEUNS-NEG-LA'};
design.DC(DC).COND = {'NEUNS-NEG'};
design.DC(DC).SES = {'LA'};

DC=10;  
design.DC(DC).name = {'NEUNS-NEU-RA'};
design.DC(DC).COND = {'NEUNS-NEU'};
design.DC(DC).SES = {'RA'};
    
DC=11;
design.DC(DC).name = {'IMP-NEG-RA'};
design.DC(DC).COND = {'IMP-NEG'};
design.DC(DC).SES = {'RA'};
    
DC=12;
design.DC(DC).name = {'NEUNS-NEG-RA'};
design.DC(DC).COND = {'NEUNS-NEG'};
design.DC(DC).SES = {'RA'};


% CONN - step 10

con.conName = 'po7fullepoch'; % CONN subirectory
con.mvarOrd = 7;        % model order
con.chanSel = '1-';    %'1-';  % chans to include   (wout Prec wout RDL)
con.useRange = false;  % cut range from trials 
con.timeRangeStart = -1; 
con.timeRangeEnd = 0; 
con.winlen =  []; % [] to disable 
con.winshf =  0;  % 0 to disable
con.winnum = 1;   % 3 windows 3% sDTF no of wins
con.decimate = 2;  %decrease sampling freq before conn calculations 

% FREQ - step 11
con.contrast2test = {[6,5], [9,8], [12,11]}; % RALA impneg=8,11; RALA neunsneg= 9,12, sham: imp-neg + neuns_neg=6,5
con.subTitle = {'theta' , 'alpha', 'beta'}; 
con.freqRange = {[3 7], [8 13], [15 30]};
con.pThresh = {0.05};
con.oneTailed = true;  % divides p-values from 2-tailed test by 2
con.testType = 'within'; %must be within or between
con.iqr = {3}; %remove extremes before stat (comment to disable)

% WHAT TO SHOW
con.pDTF = 0;
con.pNDTF = 0;
con.pSpect = 0;
con.pCohs = 0;
con.pdDTF = 0;
con.pPDC = 0;
con.pffDTF = 0;

% WHAT TO SAVE
con.sDTF = 0;
con.sNDTF = 1;
con.sSpect = 0;
con.sCohs = 0;
con.sdDTF = 0;
con.sPDC = 0;
con.sffDTF = 0;
con.sAR = 1;
con.savefigs = 0;
con.showsign =0;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

tic
%sc_runAnalysis
sc_initAnalysis
toc
