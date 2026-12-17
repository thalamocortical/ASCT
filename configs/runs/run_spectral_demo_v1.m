% Public script entry point.
repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));
localRunSpectralDemo(repo);

function localRunSpectralDemo(repo)

originalPath = path;
pathGuard = onCleanup(@()path(originalPath));

cd(repo);

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath(fullfile(repo,'configs','campaigns'));
addpath(fullfile(repo,'configs','scenarios'));
addpath(fullfile(repo,'configs','tests'));

root = getenv('ASCT_SPECTRAL_CAMPAIGN_ROOT');

assert(isfolder(root));

% Environment is independent of scientific configuration.
environmentFile = getenv('ASCT_SPECTRAL_ENV_FILE');

if isempty(environmentFile)

    paths = asct_fossil_environment(root);

else

    assert(isfile(environmentFile), ...
        'Environment configuration file does not exist.');

    E = load(environmentFile,'inputs');

    assert(isfield(E,'inputs'), ...
        'Environment file must contain an inputs structure.');

    paths = asct_campaign_environment(E.inputs,root);

end

cfg = scenario_multiverse_demo_v1(paths);

preflight = sc_preflightCampaign( ...
    cfg,cfg.paths.simulationAnatomyRoot,false);

assert(preflight.passed);

save(fullfile(root,'preflight.mat'),'preflight');


runtimePath = sc_campaignRuntimePath(repo,cfg.paths);

save(fullfile(root,'runtime_path.mat'),'runtimePath');

addpath(fullfile(repo,'configs','tests'));

required = {'sc_executeSetup', ...
    'sc_buildSimulationSetup', ...
    'sc_8_CONN','multar1m','mult_ar_calc', ...
    'sc_estimateSourceConnectivity', ...
    'sc_compareConnectivitySpectra', ...
    'sc_plotConnectivitySpectra'};

for k = 1:numel(required)

    resolved = string(which(required{k}));

    assert(startsWith(resolved,string(repo)+filesep), ...
        'Unexpected function resolution: %s',required{k});

    fprintf('%s -> %s\n',required{k},resolved);
end

test_connectivity_spectra();

scenarios = ["S201","S202","S203"];

orders = [5 7 5 7];
varNorms = [false false true true];

summary = table();
allEdges = table();

for s = 1:numel(scenarios)

    sid = scenarios(s);

    scan = fullfile(root,'SCANS',sid);

    sourceFile = fullfile(scan,'0_SIMSTUFF', ...
        'mrtlne88_0101_src.mat');

    roiFile = fullfile(scan,'0_SIMSTUFF','loc_roi.mat');

    D = dir(fullfile(scan,'baseline','6_ICA2','*_ica2.mat'));

    assert(numel(D)==1);

    icaFile = fullfile(D.folder,D.name);

    for v = 1:numel(orders)

        analysisName = "spectral_mv_"+compose("%04d",v);

        analysisDir = fullfile(scan,analysisName);

        out = fullfile(root,'RESULTS',sid,analysisName);

        assert(~isfolder(out));

        mkdir(out);

        try

            setup = sc_buildSimulationSetup( ...
                string(scan),analysisName, ...
                string(cfg.simulation.subject), ...
                string(cfg.paths.simulationAnatomyRoot), ...
                string(cfg.paths.simTemplateDataset));

            setup.rc.load = 10;
            setup.rc.stop = 10;
            setup.rc.scan = 0;
            setup.rc.useParallel = 0;
            setup.rc.simStats = 0;

            setup.con.mvarOrd = orders(v);
            setup.con.varNorm = varNorms(v);
            setup.con.removeERP = false;
            setup.con.lc = 1;
            setup.con.unc = 1;

            save(fullfile(out,'setup.mat'),'setup');

            rng(201,'twister');

            sc_executeSetup(setup);

            sc_campaignRuntimePath(repo,cfg.paths,false);

            conn = fullfile(analysisDir,'8_CONN');

            L = dir(fullfile(conn,'lc','*_VOID_mltout.mat'));
            U = dir(fullfile(conn,'unc','*_VOID_mltout.mat'));

            assert(numel(L)==1);
            assert(numel(U)==1);

            lcFile = fullfile(L.folder,L.name);
            uncFile = fullfile(U.folder,U.name);

            X = load(lcFile);
            Y = load(uncFile);

            keys = {'fsamp','recl','pord','method', ...
                'norm0','norm1','ntrls','fstart','fend', ...
                'chansel','trial_mode','incl_instant', ...
                'userange','timerangestart','timerangeend'};

            for k = 1:numel(keys)

                key = keys{k};

                assert(isfield(X.mv,key)==isfield(Y.mv,key));

                if isfield(X.mv,key)
                    assert(isequaln(X.mv.(key),Y.mv.(key)));
                end
            end

            assert(X.mv.pord==orders(v));
            assert(logical(X.mv.norm1)==varNorms(v));

            LC = double(X.NDTF);
            UNC = double(Y.NDTF);

            rng(201,'twister');

            [SRC,~,meta] = sc_estimateSourceConnectivity( ...
                sourceFile,roiFile,icaFile,uncFile,out,1024);

            roi = meta.roi;
            f = meta.frequencyHz;

            [T,M] = sc_compareConnectivitySpectra( ...
                SRC,LC,UNC,roi);

            T.Scenario = repmat(sid,height(T),1);
            T.Verse = repmat(analysisName,height(T),1);

            T.MVAR = repmat(orders(v),height(T),1);
            T.VarNorm = repmat(varNorms(v),height(T),1);

            writetable(T,fullfile(out,'edge_metrics.csv'));

            save(fullfile(out,'spectral_results.mat'), ...
                'SRC','LC','UNC','roi','f','T','M','meta', ...
                'lcFile','uncFile');

            figTitle = sprintf( ...
                '%s | p=%d | VN=%d | Preliminary', ...
                sid,orders(v),varNorms(v));

            sc_plotConnectivitySpectra( ...
                SRC,LC,UNC,roi,f,out,figTitle);

            row = table(sid,analysisName,orders(v), ...
                varNorms(v),M.meanRMSELC,M.meanRMSEUNC, ...
                M.relativeImprovement,M.edgesImproved, ...
                "passed","",string(out));

            allEdges = [allEdges;T];

            fprintf('PASS %s | p=%d | VN=%d | gain=%.2f%%\n', ...
                sid,orders(v),varNorms(v), ...
                100*M.relativeImprovement);

        catch ME

            row = table(sid,analysisName,orders(v), ...
                varNorms(v),NaN,NaN,NaN,NaN, ...
                "failed",string(ME.message),string(out));

            disp(getReport(ME,'extended','hyperlinks','off'));
        end

        row.Properties.VariableNames = { ...
            'Scenario','Verse','MVAR','VarNorm', ...
            'RMSE_LC','RMSE_UNC','RelativeImprovement', ...
            'EdgesImproved','Status','Error','OutputDir'};

        summary = [summary;row];

        writetable(summary,fullfile(root,'spectral_summary.csv'));

        if ~isempty(allEdges)
            writetable(allEdges, ...
                fullfile(root,'spectral_edge_metrics.csv'));
        end

    end
end

disp(summary);

assert(height(summary)==12);
assert(all(summary.Status=="passed"));
assert(height(allEdges)==144);

save(fullfile(root,'spectral_campaign.mat'), ...
    'summary','allEdges','cfg');

disp('ALL 12 SPECTRAL EXPERIMENTS PASSED');

end
