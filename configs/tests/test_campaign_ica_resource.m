function test_campaign_ica_resource()

repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));

addpath(genpath(fullfile(repo,'core')),'-begin');
addpath(fullfile(repo,'configs','campaigns'));

paths = asct_fossil_environment(tempdir);

model = sc_resolveCampaignICA(paths,true);

assert(isfile(model));

disp('PASS 1: Valid model and SHA-256');

bad = paths;
bad.icaClassificationSHA256 = string(repmat('0',1,64));

localExpectFailure(bad, ...
    'ASCT:Resources:ICAChecksumMismatch');

disp('PASS 2: Wrong checksum rejected');

bad = paths;
bad.icaClassificationModel = string(tempname)+".mat";

localExpectFailure(bad, ...
    'ASCT:Resources:MissingICAModel');

disp('PASS 3: Missing model rejected');

bad = rmfield(paths, ...
    {'icaClassificationModel','icaClassificationSHA256'});

assert(strlength(sc_resolveCampaignICA(bad,false))==0);

disp('PASS 4: STEP10 can omit ICA model');

localExpectFailure(bad, ...
    'ASCT:Resources:MissingICAConfig');

disp('PASS 5: Missing required configuration rejected');

disp('ALL 5 ICA RESOURCE TESTS PASSED');

end

function localExpectFailure(paths,id)

caught = false;

try
    sc_resolveCampaignICA(paths,true);
catch ME
    if ~strcmp(ME.identifier,id)
        rethrow(ME);
    end
    caught = true;
end

assert(caught,'Expected failure: %s',id);

end
