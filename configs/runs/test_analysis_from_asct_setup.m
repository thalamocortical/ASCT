clearvars

fprintf('\n=== ANALYSIS FROM ASCT SETUP TEST ===\n');

base = struct();

base.filter = struct();
base.filter.HPfreq = 2;
base.filter.LPfreq = 48;
base.filter.resampleTo = 128;

base.loc = struct();
base.loc.norm = 'cov';
base.loc.lambda = 0.1;
base.loc.noiseLev = 6;
base.loc.depthWeight = 0.5;
base.loc.recon = 'pca';

base.con = struct();
base.con.mvarOrd = 7;
base.con.chanSel = '1-';

% Deliberately omit:
%   con.varNorm
%   con.removeERP
%
% Their effective defaults should match ASCT execution.

analysis = sc_analysisFromAsctSetup(base);

assert(isequal(analysis.preprocessing.bandHz,[2 48]));
assert(analysis.preprocessing.resampleTo == 128);

assert(analysis.localization.norm == "cov");
assert(analysis.localization.lambda == 0.1);
assert(analysis.localization.noiseLev == 6);
assert(analysis.localization.depthWeight == 0.5);

assert(analysis.reconstruction.method == "pca");

assert(analysis.connectivity.mvarOrd == 7);
assert(analysis.connectivity.varNorm == true);
assert(analysis.connectivity.removeERP == false);
assert(analysis.connectivity.chanSel == "1-");

fprintf('bandHz        = [%g %g]\n',analysis.preprocessing.bandHz);
fprintf('resampleTo    = %g\n',analysis.preprocessing.resampleTo);
fprintf('norm          = %s\n',analysis.localization.norm);
fprintf('lambda        = %g\n',analysis.localization.lambda);
fprintf('noiseLev      = %g\n',analysis.localization.noiseLev);
fprintf('depthWeight   = %g\n',analysis.localization.depthWeight);
fprintf('reconstruction= %s\n',analysis.reconstruction.method);
fprintf('mvarOrd       = %g\n',analysis.connectivity.mvarOrd);
fprintf('varNorm       = %d\n',analysis.connectivity.varNorm);
fprintf('removeERP     = %d\n',analysis.connectivity.removeERP);
fprintf('chanSel       = %s\n',analysis.connectivity.chanSel);

fprintf('\nANALYSIS FROM ASCT SETUP TEST PASSED\n');
