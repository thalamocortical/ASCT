function T = sc_compareSpectralCampaigns(ref,rep,tolerance)
% Compare completed spectral campaigns.
% Both campaign roots must be explicitly provided.

if nargin<3
    tolerance = 1e-8;
end

assert(isfolder(ref));
assert(isfolder(rep));

validateattributes(tolerance,{'numeric'}, ...
    {'scalar','real','finite','nonnegative'});

A = readtable(fullfile(ref,'spectral_summary.csv'), ...
    'TextType','string');

B = readtable(fullfile(rep,'spectral_summary.csv'), ...
    'TextType','string');

keys = {'Scenario','Verse'};

A = sortrows(A,keys);
B = sortrows(B,keys);

assert(~isempty(A));
assert(height(A)==height(B));

assert(isequal(A(:,keys),B(:,keys)), ...
    'Campaign experiment identifiers differ.');

assert(height(unique(A(:,keys)))==height(A), ...
    'Duplicate experiment identifiers.');

assert(all(A.Status=="passed"));
assert(all(B.Status=="passed"));

assert(isequal(A.MVAR,B.MVAR));
assert(isequal(A.VarNorm,B.VarNorm));

types = ["SRC","LC","UNC"];

T = table();

for i = 1:height(A)

    rel = fullfile('RESULTS', ...
        A.Scenario(i),A.Verse(i), ...
        'spectral_results.mat');

    X = load(fullfile(ref,rel));
    Y = load(fullfile(rep,rel));

    assert(isequal(X.roi,Y.roi));
    assert(isequal(X.f,Y.f));

    for k = 1:numel(types)

        key = char(types(k));

        x = double(X.(key));
        y = double(Y.(key));

        assert(isequal(size(x),size(y)));
        assert(all(isfinite(x(:))));
        assert(all(isfinite(y(:))));

        absoluteError = max(abs(x(:)-y(:)));

        relativeError = norm(x(:)-y(:)) / ...
            max(norm(x(:)),eps);

        exact = isequal(x,y);
        passed = relativeError<=tolerance;

        row = table(A.Scenario(i),A.Verse(i), ...
            types(k),absoluteError,relativeError, ...
            exact,passed, ...
            'VariableNames',{'Scenario','Verse', ...
            'Tensor','MaxAbsoluteError','RelativeError', ...
            'Exact','Passed'});

        T = [T;row];

    end
end

fprintf('Reproduced tensors: %d/%d\n', ...
    nnz(T.Passed),height(T));

fprintf('Exactly equal tensors: %d/%d\n', ...
    nnz(T.Exact),height(T));

fprintf('Maximum relative error: %.12g\n', ...
    max(T.RelativeError));

end
