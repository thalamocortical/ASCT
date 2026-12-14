% RUN_SCENARIO_MULTIVERSE_DEMO_V1
%
% MATLAB GUI:
%   open this file and press Run
%
% MATLAB command:
%   run('configs/runs/run_scenario_multiverse_demo_v1.m')

scriptDir = ...
    fileparts(mfilename('fullpath'));

repo = ...
    fileparts(fileparts(scriptDir));

addpath(genpath(fullfile(repo,'core')),'-begin');

addpath( ...
    fullfile(repo,'configs','scenarios'));

addpath( ...
    fullfile(repo,'configs','campaigns'));

campaignReport = ...
    sc_runCampaign( ...
        scenario_multiverse_demo_v1());

disp(campaignReport);
