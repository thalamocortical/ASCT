clearvars
clc

repo = string(getenv('REPO'));
root = string(getenv('ORDER'));
source = string(getenv('SOURCE_SCAN'));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath('/opt/MATbox/fieldtrip');
ft_defaults;

ps = parallel.Settings;
ps.Pool.AutoCreate = false;

assert(isempty(gcp('nocreate')));

orders = [
    1 2 3 4
    4 3 2 1
    3 1 4 2
];

groups = ["D","E","F"];

expectedOrder = [5 7 5 7];
expectedVarNorm = [0 0 1 1];

groupColumn = strings(0,1);
positionColumn = zeros(0,1);
verseColumn = zeros(0,1);
rngChangedColumn = false(0,1);
resultColumn = strings(0,1);
elapsedColumn = zeros(0,1);

for g = 1:numel(groups)

    group = groups(g);

    groupRoot = fullfile(root,'RESULTS',group);

    cd(groupRoot);

    rng(201,'twister');

    fprintf('\n========== GROUP %s ==========\n',group);

    for k = 1:4

        v = orders(g,k);

        verseName = string(sprintf('mv_%04d',v));

        referenceFolder = fullfile(source, ...
            "scenario_multiverse_demo_v1__"+verseName);

        S = load(fullfile( ...
            referenceFolder,'multiverse_setup.mat'));

        assert(isfield(S,'runsetup'), ...
            'Expected saved runsetup.');

        runsetup = S.runsetup;

        assert(runsetup.con.mvarOrd==expectedOrder(v));
        assert(double(runsetup.con.varNorm)==expectedVarNorm(v));

        assert(runsetup.rc.load==10 && runsetup.rc.stop==10, ...
            'Expected original STEP10 configuration.');

        outputName = "order_"+verseName;

        % Relocate absolute paths embedded in the saved setup.

        runsetup = relocateValue( ...
            runsetup,source,groupRoot);

        runsetup.rc.expFolder = char(groupRoot);
        runsetup.rc.analysisName = char(outputName);
        runsetup.rc.sigroiName = 'baseline';

        % Explicit STEP10 execution contract.
        runsetup.rc.load = 10;
        runsetup.rc.stop = 10;
        runsetup.rc.scan = 0;

        assert(isfolder(fullfile( ...
            runsetup.rc.expFolder, ...
            runsetup.rc.sigroiName, ...
            '7_SOURCEACT')));

        runsetup.rc.useParallel = 0;
        if isfield(runsetup.rc,'sim')
            runsetup.rc.sim = [];
        end

        assert(~isfolder(fullfile( ...
            groupRoot,outputName)));

        before = rng;

        fprintf( ...
            'ORDER START | %s | position=%d | verse=%d\n', ...
            group,k,v);

        timer = tic;

        sc_executeSetup(runsetup);

        elapsed = toc(timer);

        after = rng;

        rngChanged = ~isequaln(before,after);

        save(fullfile(groupRoot, ...
            outputName+"__rng.mat"), ...
            'before','after','rngChanged','runsetup');

        outputRoot = fullfile(groupRoot,outputName);

        files = dir(fullfile( ...
            outputRoot,'8_CONN','**','*mltout.mat'));

        assert(numel(files)==1, ...
            'Expected exactly one connectivity result.');

        result = string(fullfile( ...
            files.folder,files.name));

        X = load(result,'DTF','NDTF','PDC');

        assert(isfield(X,'DTF'));
        assert(isfield(X,'NDTF'));
        assert(isfield(X,'PDC'));

        assert(all(isfinite(X.NDTF(:))));

        groupColumn(end+1,1) = group;
        positionColumn(end+1,1) = k;
        verseColumn(end+1,1) = v;
        rngChangedColumn(end+1,1) = rngChanged;
        resultColumn(end+1,1) = result;
        elapsedColumn(end+1,1) = elapsed;

        T = table(groupColumn,positionColumn, ...
            verseColumn,rngChangedColumn, ...
            resultColumn,elapsedColumn, ...
            'VariableNames',{'group','position', ...
            'verse','rngChanged','resultFile', ...
            'elapsedSeconds'});

        writetable(T,fullfile(root,'execution_manifest.csv'));

        fprintf( ...
            'ORDER PASS | %s | verse=%d | RNG changed=%d | %.2fs\n', ...
            group,v,rngChanged,elapsed);

        assert(isempty(gcp('nocreate')));

    end

end

assert(height(T)==12);

disp('ALL 12 STEP10 ANALYSES PASSED');

%% Compare configurations, not their execution positions.

allGroups = ["C","D","E","F"];

pairs = nchoosek(1:4,2);

metrics = ["DTF","NDTF","PDC"];

pairColumn = strings(0,1);
verseColumn = zeros(0,1);
metricColumn = strings(0,1);
equalColumn = false(0,1);
errorColumn = zeros(0,1);

for v = 1:4

    paths = strings(4,1);

    verseName = string(sprintf('mv_%04d',v));

    F = dir(fullfile(source, ...
        "scenario_multiverse_demo_v1__"+verseName, ...
        '8_CONN','**','*mltout.mat'));

    assert(numel(F)==1);

    paths(1) = string(fullfile(F.folder,F.name));

    for g = 1:3

        idx = T.group==groups(g) & T.verse==v;

        assert(nnz(idx)==1);

        paths(g+1) = T.resultFile(idx);

    end

    for p = 1:size(pairs,1)

        i = pairs(p,1);
        j = pairs(p,2);

        X = load(paths(i),'DTF','NDTF','PDC');
        Y = load(paths(j),'DTF','NDTF','PDC');

        for metric = metrics

            x = X.(char(metric));
            y = Y.(char(metric));

            assert(isequal(size(x),size(y)));
            assert(all(isfinite(x(:))));
            assert(all(isfinite(y(:))));

            same = isequaln(x,y);

            delta = max(abs( ...
                double(x(:))-double(y(:))));

            pairName = allGroups(i)+"/"+allGroups(j);

            pairColumn(end+1,1) = pairName;
            verseColumn(end+1,1) = v;
            metricColumn(end+1,1) = metric;
            equalColumn(end+1,1) = same;
            errorColumn(end+1,1) = delta;

            fprintf( ...
                '%s | V%d | %s | equal=%d | error=%.16g\n', ...
                pairName,v,metric,same,delta);

        end

    end

end

R = table(pairColumn,verseColumn,metricColumn, ...
    equalColumn,errorColumn, ...
    'VariableNames',{'pair','verse','metric', ...
    'identical','maxAbsError'});

assert(height(R)==72);

writetable(R,fullfile(root,'order_regression.csv'));

summary = struct();

summary.executed = height(T);
summary.rngChanged = nnz(T.rngChanged);
summary.compared = height(R);
summary.identical = nnz(R.identical);
summary.maxAbsError = max(R.maxAbsError);

save(fullfile(root,'order_summary.mat'), ...
    'summary','T','R');

disp(summary);

fprintf('ORDER REGRESSION: %d/%d IDENTICAL\n', ...
    summary.identical,summary.compared);

fprintf('RNG MUTATIONS: %d/12\n', ...
    summary.rngChanged);

assert(all(R.identical), ...
    'Order or reference regression failed.');

disp('M3 STEP10 ORDER REGRESSION PASSED');

% External completion marker, independent of MATLAB shutdown.
fid = fopen(fullfile(root,'COMPUTATION_PASSED'),'w');

assert(fid>=0);

fprintf(fid,'72/72 exact comparisons\n');

fclose(fid);

function value = relocateValue(value,oldRoot,newRoot)

if ischar(value)

    value = strrep(value,char(oldRoot),char(newRoot));

elseif isstring(value)

    value = replace(value,oldRoot,newRoot);

elseif isstruct(value)

    fields = fieldnames(value);

    for i = 1:numel(value)
        for k = 1:numel(fields)

            field = fields{k};

            value(i).(field) = relocateValue( ...
                value(i).(field),oldRoot,newRoot);

        end
    end

elseif iscell(value)

    for k = 1:numel(value)

        value{k} = relocateValue( ...
            value{k},oldRoot,newRoot);

    end

end

end
