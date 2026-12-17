function test_campaign_serial_policy()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(fullfile(repo,'core','runner'));

settings = parallel.Settings;

original = settings.Pool.AutoCreate;

assert(isempty(gcp('nocreate')));

guard = sc_campaignSerialPolicy(0);

assert(~settings.Pool.AutoCreate);

disp('PASS 1: Serial policy disables automatic pool creation');

clear guard

assert(settings.Pool.AutoCreate == original);

disp('PASS 2: Original policy restored');

guard = sc_campaignSerialPolicy(4);

assert(isempty(guard));

assert(settings.Pool.AutoCreate == original);

disp('PASS 3: Parallel mode preserves caller settings');

try
    localFail();
catch ME
    assert(strcmp(ME.identifier,'ASCT:Test:ExpectedFailure'));
end

assert(settings.Pool.AutoCreate == original);

disp('PASS 4: Policy restored after exception');

disp('ALL SERIAL POLICY TESTS PASSED');

end

function localFail()

guard = sc_campaignSerialPolicy(0);

error('ASCT:Test:ExpectedFailure','Intentional failure');

end
