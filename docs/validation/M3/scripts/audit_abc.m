clearvars
clc

ref = string(getenv('REF'));
acceptance = string(getenv('ACCEPTANCE'));
audit = string(getenv('AUDIT'));

roots = [
    fullfile(ref,'A','RESULTS')
    fullfile(ref,'B','RESULTS')
    fullfile(acceptance,'C','RESULTS')
];

names = ["A","B","C"];

pairs = [
    1 2
    1 3
    2 3
];

%% Connectivity

pairColumn = strings(0,1);
fileColumn = strings(0,1);
tensorColumn = strings(0,1);
identical = false(0,1);
maxAbsError = zeros(0,1);

for q = 1:size(pairs,1)

    i = pairs(q,1);
    j = pairs(q,2);

    pairName = names(i)+"/"+names(j);

    A = dir(fullfile(roots(i),'**','*mltout.mat'));
    B = dir(fullfile(roots(j),'**','*mltout.mat'));

    assert(numel(A)==5 && numel(B)==5, ...
        'Unexpected number of connectivity outputs.');

    for k = 1:numel(A)

        fileA = string(fullfile(A(k).folder,A(k).name));

        relative = extractAfter( ...
            fileA,strlength(roots(i))+1);

        fileB = fullfile(roots(j),relative);

        assert(isfile(fileB));

        X = load(fileA,'DTF','NDTF','PDC');
        Y = load(fileB,'DTF','NDTF','PDC');

        metrics = ["DTF","NDTF","PDC"];

        for metric = metrics

            x = X.(char(metric));
            y = Y.(char(metric));

            assert(isequal(size(x),size(y)));

            assert(all(isfinite(x(:))));
            assert(all(isfinite(y(:))));

            same = isequaln(x,y);

            delta = max(abs( ...
                double(x(:))-double(y(:))));

            pairColumn(end+1,1) = pairName;
            fileColumn(end+1,1) = relative;
            tensorColumn(end+1,1) = metric;
            identical(end+1,1) = same;
            maxAbsError(end+1,1) = delta;

            fprintf('%s | %s | %s | equal=%d | error=%.16g\n', ...
                pairName,relative,metric,same,delta);

        end

    end

end

T = table(pairColumn,fileColumn,tensorColumn, ...
    identical,maxAbsError);

writetable(T,fullfile(audit,'connectivity_ABC.csv'));

fprintf('IDENTICAL CONNECTIVITY TENSORS: %d/%d\n', ...
    nnz(T.identical),height(T));

assert(height(T)==45);

%% ICA classification

icaPair = strings(0,1);
icaTableEqual = false(0,1);
icaSelectionEqual = false(0,1);

for q = 1:size(pairs,1)

    i = pairs(q,1);
    j = pairs(q,2);

    A = dir(fullfile(roots(i),'**','classif_table.mat'));

    assert(numel(A)==1);

    fileA = string(fullfile(A.folder,A.name));

    relative = extractAfter( ...
        fileA,strlength(roots(i))+1);

    fileB = fullfile(roots(j),relative);

    assert(isfile(fileB));

    tableEqual = isequaln(load(fileA),load(fileB));

    A = dir(fullfile(roots(i), ...
        '**','mrtlne88_0101_sim_ica2.mat'));

    assert(numel(A)==1);

    fileA = string(fullfile(A.folder,A.name));

    relative = extractAfter( ...
        fileA,strlength(roots(i))+1);

    fileB = fullfile(roots(j),relative);

    X = load(fileA,'data_ica2');
    Y = load(fileB,'data_ica2');

    idxA = X.data_ica2.ICA.best_iter.index;
    idxB = Y.data_ica2.ICA.best_iter.index;

    brainA = X.data_ica2.ICA.iter(idxA).brain_ic;
    brainB = Y.data_ica2.ICA.iter(idxB).brain_ic;

    selectionEqual = isequaln(brainA,brainB) ...
        && isequaln(idxA,idxB);

    icaPair(end+1,1) = names(i)+"/"+names(j);
    icaTableEqual(end+1,1) = tableEqual;
    icaSelectionEqual(end+1,1) = selectionEqual;

    fprintf('ICA %s/%s | table=%d | selection=%d\n', ...
        names(i),names(j),tableEqual,selectionEqual);

    clear X Y

end

ICA = table(icaPair,icaTableEqual,icaSelectionEqual);

writetable(ICA,fullfile(audit,'ica_ABC.csv'));

%% Simulation inputs

inputFiles = [
    "loc_roi.mat"
    "mrtlne88_0101_sim.mat"
    "mrtlne88_0101_src.mat"
];

inputPair = strings(0,1);
inputFile = strings(0,1);
inputVariable = strings(0,1);
inputClass = strings(0,1);
inputIdentical = false(0,1);

for q = 1:size(pairs,1)

    i = pairs(q,1);
    j = pairs(q,2);

    for f = inputFiles'

        A = dir(fullfile(roots(i),'**','0_SIMSTUFF',f));

        assert(numel(A)==1);

        fileA = string(fullfile(A.folder,A.name));

        relative = extractAfter( ...
            fileA,strlength(roots(i))+1);

        fileB = fullfile(roots(j),relative);

        assert(isfile(fileB));

        varsA = whos('-file',fileA);
        varsB = whos('-file',fileB);

        namesA = string({varsA.name});
        namesB = string({varsB.name});

        assert(isequal(sort(namesA),sort(namesB)));

        for variable = namesA

            X = load(fileA,char(variable));
            Y = load(fileB,char(variable));

            x = X.(char(variable));
            y = Y.(char(variable));

            same = isequaln(x,y);

            inputPair(end+1,1) = names(i)+"/"+names(j);
            inputFile(end+1,1) = f;
            inputVariable(end+1,1) = variable;
            inputClass(end+1,1) = string(class(x));
            inputIdentical(end+1,1) = same;

            fprintf('INPUT %s/%s | %s | %s | %s | equal=%d\n', ...
                names(i),names(j),f,variable,class(x),same);

            clear X Y x y

        end

    end

end

INPUT = table(inputPair,inputFile,inputVariable, ...
    inputClass,inputIdentical);

writetable(INPUT,fullfile(audit,'simulation_inputs_ABC.csv'));

%% Summary

summary = struct();

summary.connectivityCompared = height(T);
summary.connectivityIdentical = nnz(T.identical);
summary.maxAbsError = max(T.maxAbsError);
summary.icaTablesIdentical = nnz(ICA.icaTableEqual);
summary.icaSelectionsIdentical = nnz(ICA.icaSelectionEqual);
summary.inputVariablesCompared = height(INPUT);
summary.inputVariablesIdentical = nnz(INPUT.inputIdentical);

summary.connectivityPassed = all(T.identical);
summary.icaPassed = all(ICA.icaTableEqual) ...
    && all(ICA.icaSelectionEqual);

summary.inputsPassed = all(INPUT.inputIdentical);

save(fullfile(audit,'audit_summary.mat'), ...
    'summary','T','ICA','INPUT');

disp(summary);

if summary.connectivityPassed && summary.icaPassed
    disp('ABC CONNECTIVITY AND ICA REGRESSION PASSED');
else
    disp('ABC CONNECTIVITY OR ICA REGRESSION FAILED');
end

if summary.inputsPassed
    disp('ABC SIMULATION INPUT REGRESSION PASSED');
else
    disp('ABC SIMULATION INPUT REVIEW REQUIRED');
    disp(INPUT(~INPUT.inputIdentical,:));
end

endFile = fullfile(audit,'AUDIT_COMPLETED');

fid = fopen(endFile,'w');

fprintf(fid,'completed\n');

fclose(fid);
