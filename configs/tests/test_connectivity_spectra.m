function test_connectivity_spectra()

roi = ["A","B"];
SRC = ones(2,2,3);
LC = SRC;
UNC = 2*SRC;

[T,M] = sc_compareConnectivitySpectra(SRC,LC,UNC,roi);

assert(height(T)==2);
assert(all(T.RMSE_LC_SRC==0));
assert(all(T.RMSE_UNC_SRC==1));
assert(all(T.LC_Gain==1));
assert(all(abs(T.Cosine_UNC_SRC-1)<1e-12));
assert(M.edgesImproved==2);
assert(M.relativeImprovement==1);

disp('PASS: identical and scaled spectra');

SRC = zeros(2,2,3);
LC = SRC;
UNC = SRC;

[T,M] = sc_compareConnectivitySpectra(SRC,LC,UNC,roi);

assert(all(isnan(T.Cosine_LC_SRC)));
assert(all(T.LC_Gain==0));
assert(M.edgesUnchanged==2);
assert(isnan(M.relativeImprovement));

disp('PASS: zero connectivity');

caught = false;

try
    sc_compareConnectivitySpectra( ...
        zeros(2,2,3),zeros(2,2,4),zeros(2,2,3),roi);
catch ME
    caught = strcmp(ME.identifier, ...
        'ASCT:Spectral:ShapeMismatch');
end

assert(caught);

disp('PASS: invalid dimensions rejected');

disp('ALL SPECTRAL UNIT TESTS PASSED');

end
