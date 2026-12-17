function sc_arstat(rc, con)

% Summarize the trial count and AR diagnostics from the same connectivity file.
% Reads lc/DC*/*_mltout.mat and writes AR_summary.csv in the connectivity folder.

disp([newline 'preparing AR statistics....' newline])

% --- Paths ---
covRoot   = fullfile(rc.expFolder, rc.analysisName, '8_CONN', ...
    con.conName, 'lc');
outDir    = fullfile(rc.expFolder, rc.analysisName, '8_CONN', con.conName);
if ~exist(outDir, 'dir'), mkdir(outDir); end
outCSV = fullfile(outDir, 'AR_summary.csv');

fprintf('Covariance root: %s\n', covRoot);

fprintf('\n--- Scanning %s for residual covariance diagonals ---\n', covRoot);

if ~exist(covRoot, 'dir')
    error('Covariance root does not exist: %s', covRoot);
end

dcDirs = dir(fullfile(covRoot, 'DC*'));
dcDirs = dcDirs([dcDirs.isdir]);
fprintf('  Found %d DC folder(s): %s\n', numel(dcDirs), ...
    strjoin({dcDirs.name}, ', '));

covFiles = [];
for d = 1:numel(dcDirs)
    f = dir(fullfile(covRoot, dcDirs(d).name, '*_mltout.mat'));
    covFiles = [covFiles; f]; %#ok<AGROW>
end
fprintf('  Total files: %d\n', numel(covFiles));

nC = numel(covFiles);
subC  = strings(nC,1);
dcC   = strings(nC,1);
winC  = strings(nC,1);
nTrials = nan(nC,1);
avgD  = nan(nC,1);
arstable = nan(nC,1);
arwhite = nan(nC,1);
keepC = false(nC,1);

for i = 1:nC
    fpath = fullfile(covFiles(i).folder, covFiles(i).name);

    [~, dcName] = fileparts(covFiles(i).folder);
    dcC(i)  = string(dcName);
    winC(i) = string(con.conName);

    % Filename: <subject>_<condition>_mltout.mat
    % Condition can contain underscores. Strip the trailing _mltout.mat
    % then split on the LAST underscore to get subject and condition.
    base = regexprep(covFiles(i).name, '_mltout\.mat$', '');
    % Try to detect condition as "stay_left" / "shift_right" pattern
    tok = regexp(base, '^(.*)_(stay|shift)_([^_]+)$', 'tokens', 'once');
    if ~isempty(tok)
        subC(i) = string(tok{1});
        % condition = tok{2} + "_" + tok{3};  % not used currently
    else
        % Fallback: subject is everything before the last underscore
        und = find(base == '_', 1, 'last');
        if ~isempty(und)
            subC(i) = string(base(1:und-1));
        else
            subC(i) = string(base);
        end
    end

    try
        S = load(fpath, 'ARs', 'mv');
        V = S.ARs.V;
        avgD(i)  = mean(diag(V));

        arstable(i) = S.ARs.diag.stability.stable;
        arwhite(i) = S.ARs.diag.whiteness.valid;

        if isfield(S, 'mv') && isfield(S.mv, 'ntrls')
            count = S.mv.ntrls;
            if isnumeric(count) && isscalar(count) && isfinite(count) && count > 0
                nTrials(i) = count;
            end
        end

        keepC(i) = true;
    catch
        continue;
    end
end

keyC  = subC + "|" + dcC;
keepC = dedupKeepSimple(keyC, keepC);

T = table(subC(keepC), winC(keepC), dcC(keepC), nTrials(keepC), ...
    avgD(keepC), diagnosticStatus(arstable(keepC)), diagnosticStatus(arwhite(keepC)), ...
    'VariableNames', {'Subject','Window','DC','nTrials','avgVr','ARstable','whiteness'});
T = sortrows(T, {'Window','Subject','DC'});

T.avgVr = round(T.avgVr, 2);   % 3 decimal places
disp(T);

writetable(T, outCSV);
fprintf('\nSaved: %s\n', outCSV);

end

function status = diagnosticStatus(values)
status = repmat("unknown", size(values));
status(values == 1) = "ok";
status(values == 0) = "failed";
end

% Local helper
    function keep = dedupKeepSimple(key, keep)
        keepNew  = false(size(keep));
        uniqKeys = unique(key(keep));
        for u = 1:numel(uniqKeys)
            idx = find(key == uniqKeys(u) & keep, 1, 'first');
            if ~isempty(idx)
                keepNew(idx) = true;
            end
        end
        keep = keepNew;
    end

