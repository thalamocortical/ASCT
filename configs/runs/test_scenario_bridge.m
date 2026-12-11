rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(genpath(fullfile(rootDir,'core')));
addpath(genpath(fullfile(rootDir,'configs')));

s1 = S101();
s2 = S102();

a1 = sc_toAsctScenario(s1);
a2 = sc_toAsctScenario(s2);

assert(strcmp(a1.id,'S101'));
assert(strcmp(a2.id,'S102'));

assert(a1.n_sources == 4);
assert(a2.n_sources == 4);

assert(numel(a1.loc.ROI) == 4);
assert(numel(a2.loc.ROI) == 4);

assert(isequal(a1.conn,[1 2 50 0.1]));

assert(isequal(a2.conn,[
    1 2 50 0.1
    3 4 30 0.1
]));

assert(a1.randomSeed == 101);
assert(a2.randomSeed == 102);

assert(a1.residualnoise == 0);
assert(a2.residualnoise == 0);

disp('=================================');
disp('SCENARIO BRIDGE TEST PASSED');
disp('=================================');

disp('S101 ground truth:');
disp(a1.conn);

disp('S102 ground truth:');
disp(a2.conn);
