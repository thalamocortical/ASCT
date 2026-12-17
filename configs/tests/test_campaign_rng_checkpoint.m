function test_campaign_rng_checkpoint()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

root = tempname;
mkdir(root);

original = rng;

guard = onCleanup(@()rng(original));

rng(201,'twister');

before = rng;

sc_campaignRNGCheckpoint(root,"S201","start");

assert(isequal(rng,before));

A = load(fullfile(root,'RNG','S201__start.mat'));

assert(isequal(A.state,before));

disp('PASS 1: RNG captured without mutation');

x = randn(100,1);

rng(A.state);

y = randn(100,1);

assert(isequal(x,y));

disp('PASS 2: RNG checkpoint replay exact');

sc_campaignRNGCheckpoint(root,"S201","end");

assert(isfile(fullfile(root,'RNG','S201__end.mat')));

disp('PASS 3: Independent stage checkpoints');

disp('ALL RNG CHECKPOINT TESTS PASSED');

end
