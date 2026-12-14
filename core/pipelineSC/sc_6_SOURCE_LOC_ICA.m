loadFolder = fullfile (rc.analysisFolder, '6_ICA2' );
saveFolder = fullfile (rc.analysisFolder, '7_SOURCEACT' );

if isfield(rc, 'ica2Name')
    loadFolder = fullfile (rc.expFolder, rc.ica2Name, '6_ICA2' );
end

if exist(loadFolder)
    infile_all = sc_reading(loadFolder, '*ica2.mat');
    infile = infile_all;
else
    error( 'There are no ICA2 data in the /6_ICA2 folder' );
end

if exist('begId') && exist('endId')
    infile = infile_all(begId : endId);
end

isSimulation = ismember(lower(string(rc.dataFormat)), ["itab-sim","syn-sim"]);

mrisubj = [];
for ds = 1:length(infile)   % to avoid repeating of MRI religm for multiple sessions from a single dubj
    [~,dsname,~] = fileparts(infile{ds});
    dsname = char(strrep(dsname, '_ica2', ''));
    if isSimulation
        assert(isfield(rc,'simMri') && ~isempty(rc.simMri), ...
            'ASCT:Simulation:MissingSubject', ...
            'Simulation setup requires rc.simMri.');
        mrisubj{ds} = rc.simMri;
    elseif rc.scan
        mrisubj{ds} = rc.simMri;
    else
        mrisubj{ds} = dsname(design.idPosStart:design.idPosEnd);  % normal mode of analysis - no simulation / scan
    end
end
mrisubj = unique(mrisubj);

%%% MRI / MEG / EEG Relignement %%%

if rc.load <= 7 && ~isSimulation

    if ~isempty(rc.mriRawFolder)

        %%%%% individual realistic models

        sc_mriRealignment_indiv(rc, mrisubj, infile, chan, loc);
    end

    %%%%% template models and template sensors

    if isempty(rc.mriRawFolder)  && isempty(rc.elecRealPos)

    end


    %%%%% template models and measured sensors

    if isempty(rc.mriRawFolder) && ~isempty(rc.elecRealPos)
        if strcmp(rc.dataFormat, 'ctf')
            for ds = 1:length(mrisubj)
                disp (strcat('DS: ', char(mrisubj{ds}), '; Realigning electrode coord system to ACPC...'));
                sc_templateRealignment_fn(rc, char(mrisubj{ds}), infile, chan);
            end
        else
            error('currently, for MEG measured sensors with MRI template, only CTF format is supported ')
        end    
    end


end


%% SOURCE MODEL  + SOURCE LOC %%%
% FIXME - valid if no multiple sessions present; mrisubj = infile

%if stop not requested after realignment. to continue FS data are required for indiv models

%%% CREATING HEAD / SOURCE MODELS

if isSimulation
    % Simulated data use a prepared, read-only anatomy pack. No T1
    % realignment, FreeSurfer reconstruction, or sensor realignment is
    % required here.
    for ds = 1:length(mrisubj)
        scpath = sc_simulationAnatomyPath(rc, string(mrisubj{ds}));
        fprintf('Simulation anatomy PASS: %s\n', scpath);
    end
elseif ~isempty(rc.mriRawFolder)   % individual realistic models for real data
    for ds = 1:length(mrisubj)
        mripath = char(fullfile(rc.expFolder, rc.mriRawFolder, mrisubj{ds}));
        scpath = fullfile(mripath, 'SC');
        if isfield(rc,'multiverseIsolatedLeadfield') && rc.multiverseIsolatedLeadfield
            assert(isfile(fullfile(scpath,'sourcemodel_indiv_acpc.mat')) && ...
                isfile(fullfile(scpath,'headmodel_indiv_acpc.mat')), ...
                'ASCT:M2:MissingIndividualModel', ...
                'Individual model missing in %s. Build it with a separate singleverse first.',scpath);
        else
            sc_createSrcModel(rc, char(mrisubj(ds)))
        end
    end
else
    disp('CAUTION: No T1 scans declared. Template models will be used...')
    if ~isfield(rc, 'headTemplate') || isempty(rc.headTemplate)
        disp('SPM8 template selected');
    else
        disp(['A custom template <strong> ' rc.headTemplate ' </strong> selected']);
    end
end

if ~(rc.stop == 7)

    for ds = 1:length(infile)  %parfor

        [~,dsname,~] = fileparts(infile(ds));
        dsname = char(strrep(dsname, '_ica2', ''));

        disp(['Processing DS: ' dsname]);

        if isSimulation
            mriname = rc.simMri;
        elseif rc.scan
            mriname = rc.simMri;
        else        % normal exp mode
            mriname = dsname(design.idPosStart :design.idPosEnd);
        end

        if isSimulation || ~isempty(rc.mriRawFolder)   % prepared simulation or individual real-data models

            if isSimulation
                scpath = sc_simulationAnatomyPath(rc, string(mriname));
            else
                scpath = fullfile(rc.expFolder, rc.mriRawFolder, mriname, 'SC');
            end
            disp(strcat('DS: ', mriname, '; loading head/source models...'));
            tmpload = load (fullfile(scpath, 'sourcemodel_indiv_acpc.mat'));
            sourcemodel_indiv_acpc = tmpload.sourcemodel_indiv_acpc;
            tmpload = load (fullfile(scpath, 'headmodel_indiv_acpc.mat'));
            headmodel_indiv_acpc = tmpload.headmodel_indiv_acpc;
            
            
            % disp (strcat('DS: ', mriname, '; localizing independent components...'));
            cprintf('*blue', strcat('DS: ', mriname, '; localizing independent components...\n'));


            if isSimulation
                % Simulated MEG already carries the sensor geometry used
                % by preprocessing. Reuse it and order it exactly like
                % the precomputed leadfield instead of requiring the
                % obsolete sens_acpc.mat realignment artifact.
                if isfield(rc,'usePrevFolder') && rc.usePrevFolder > 0 && isfield(rc,'prevFolder')
                    sensorRoot = rc.prevFolder;
                else
                    sensorRoot = rc.analysisFolder;
                end

                sensorFile = fullfile(sensorRoot, '1_PREPROCESSED', 'sensors.mat');
                assert(isfile(sensorFile), ...
                    'ASCT:Simulation:MissingSensors', ...
                    'Simulation sensor geometry missing: %s', sensorFile);

                tmpsens = load(sensorFile);
                assert(isfield(tmpsens,'sens'), ...
                    'ASCT:Simulation:InvalidSensors', ...
                    'Variable sens missing from %s', sensorFile);

                sens_acpc = tmpsens.sens;

                if isfield(sourcemodel_indiv_acpc,'label')
                    sens_acpc = sc_trim_sens( ...
                        sourcemodel_indiv_acpc.label, sens_acpc);
                end
            else
                tmpload = load(fullfile(scpath, 'sens_acpc'));
                sens_acpc = tmpload.sens_acpc;
            end

            data_icloc = sc_sourceLocalize(rc, char(infile(ds)), chan, scpath, headmodel_indiv_acpc, sourcemodel_indiv_acpc, sens_acpc, loc);
            % if rc.eeg
            %     % load(fullfile(scpath, 'elec_acpc'))                
            %     data_icloc = sc_sourceLocalize(rc, char(infile(ds)), chan, scpath, headmodel_indiv_acpc, sourcemodel_indiv_acpc, elec_acpc, loc);
            % end
            % if rc.meg
            %     % load(fullfile(scpath, 'grad_acpc'))
            %     data_icloc = sc_sourceLocalize(rc, char(infile(ds)), chan, scpath, headmodel_indiv_acpc, sourcemodel_indiv_acpc, grad_acpc, loc);
            % end
        end



        if ~isSimulation && isempty(rc.mriRawFolder)   % TEMPLATE models (no individual T1 scans)
            if rc.eeg
                if isempty(rc.headTemplate)
                    tmpload = load('standard_bem');
                    headmodel = tmpload.vol;
                    sourcemodel = ft_read_headshape(fullfile(rc.asctdir, 'MNE_functions', 'standard_mesh_atlases', 'cortex_20484.surf.gii'));
                    disp('CAUTION: standard_bem template used as a headmodel')
                    disp('CAUTION: cortex_20484.surf template used as a sourcemodel')
                else
                    tmpload = load(rc.headTemplate);
                    headmodel = tmpload.vol;
                    tmpdata = load(rc.sourceTemplate);
                    sourcemodel = tmpdata.sourcemodel_indiv_acpc;
                end
            end
            if rc.meg
                if isempty(rc.headTemplate)
                    tmpload = load('standard_headmodel_singleshell');
                    headmodel = tmpload.vol;
                    disp('CAUTION: standard singleshell template used as a headmodel')
                    sourcemodel = ft_read_headshape(fullfile(rc.asctdir, 'MNE_functions', 'standard_mesh_atlases', 'cortex_20484.surf.gii'));
                    disp('CAUTION: cortex_20484.surf template used as a sourcemodel')
                else
                    tmpload = load(rc.headTemplate);
                    headmodel = tmpload.headmodel_indiv_acpc;
                    tmpload = load(rc.sourceTemplate);
                    sourcemodel = tmpload.sourcemodel_indiv_acpc;
                end
            end

            % fit template to elecpos if requested

            % if ~isfield(chan, 'elecmat_fit2templ') || chan.elecmat_fit2templ == 0
            %     % no adjustment
            % else
            %     % fine adjustment of the
            % end

            % save realign figs (for individual templates this saving is done during relaignment)
            % sc_plot_realign(headmodel, sourcemodel, tlck.elec, fullfile(saveFolder, 'sensors', sttcat('realignment_', dsname, '.fig')))

            tmpload = [];
            data_icloc = sc_sourceLocalize(rc, char(infile(ds)), chan, [], headmodel, sourcemodel, [], loc);

        end
    end

    clear tmpload

else
    if isSimulation
        disp('STOP requested after simulation anatomy validation.')
    elseif isempty(rc.mriRawFolder)
        disp('STOP requested after realignment.')
    else
        disp('STOP requested after realignment. Check FreeSurfer stuff before continuing')
    end

end
