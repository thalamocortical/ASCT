% simulated Data from Sara's MEG recording on individual head/sourcemodel
% when using Sara's signal here's her description:

% specifically I assigned a realistic signal in the left and right angular gyrus and the same signal (+ noise) in the pcc parcel and in mpfc.
% The difference between your simulation and my simulation is that you need two shifted signals to see a directionality. So I use the same signal of PCC (+ noise) but shifted in time in MPFC.

function [simFolder] = sc_create_simdata(scansim, ver, sigx, sigy, sigz, i)

disp('preparing SIM DATA..');

% Simulation assets and output locations are explicit runtime inputs.
assert(isfield(scansim,'anatomyRoot') && ...
       strlength(string(scansim.anatomyRoot)) > 0, ...
    'ASCT:Simulation:MissingAnatomyRoot', ...
    'scansim.anatomyRoot must point to a prepared simulation anatomy root.');
assert(isfield(scansim,'outputRoot') && ...
       strlength(string(scansim.outputRoot)) > 0, ...
    'ASCT:Simulation:MissingOutputRoot', ...
    'scansim.outputRoot must point to the scenario output directory.');

if isfield(scansim,'subject') && strlength(string(scansim.subject)) > 0
    simSubject = string(scansim.subject);
else
    simSubject = "mrtlne88_0101";
end

assetRc = struct('simulationAnatomyRoot', string(scansim.anatomyRoot));
scpath = sc_simulationAnatomyPath(assetRc, simSubject);

srcData = load(fullfile(scpath,'sourcemodel_indiv_acpc.mat'), ...
    'sourcemodel_indiv_acpc');
headData = load(fullfile(scpath,'headmodel_indiv_acpc.mat'), ...
    'headmodel_indiv_acpc');
sourcemodel_indiv_acpc = srcData.sourcemodel_indiv_acpc;
headmodel_indiv_acpc = headData.headmodel_indiv_acpc;

% clearvars -except nodes sigx sigy sigz headmodel_indiv_acpc sourcemodel_indiv_acpc residual_ICA



figs = 0;
fsin = 1024;
fsout = 128;
savevolsig = 0;  % save whole volume / sourcemodel signal for performance metrics

clearvars n_sources

if isfield(scansim,'scenarioConfig') && ~isempty(scansim.scenarioConfig)

    legacyScenario = sc_toAsctScenario(scansim.scenarioConfig);

    conn = legacyScenario.conn;
    loc.ROI = legacyScenario.loc.ROI;
    n_sources = legacyScenario.n_sources;

    parcelnoise = legacyScenario.parcelnoise;
    residualnoise = legacyScenario.residualnoise;
    residualshuffle = legacyScenario.residualshuffle;
    whnoise = legacyScenario.whnoise;
    gaussnoise = legacyScenario.gaussnoise;

    if ~isempty(legacyScenario.randomSeed)
        rng(legacyScenario.randomSeed,'twister');
    end

else

    % Historical numerical scenario API.
    sc_scenarios;

end

if ~exist('residualnoise'); residualnoise = 0; end
if ~exist('parcelnoise'); parcelnoise = 0; end
if ~exist('whnoise'); whnoise = 0; end
if ~exist('gaussnoise'); gaussnoise = 0; end



% if scansim.createdata

    % chan mix, time mix
    % if residualnoise
    %         load('/home/devv/Exp/SIM/ITAB-sim/0_raw/residual_ica.mat');
    %         residual_ica.residual_ica.:,1:301900);
    %         if  residualshuffle == 1
    %             residual_ica.sh = residual_ica.
    %             for ch = 1:size(residual_ica.1)
    %                 rvec = randperm(301900);
    %                 svec = residual_ica.ch,:);
    %                 residual_ica.sh(ch,:) = svec(rvec);
    %             end
    %         end
    %     residual_ica.= residual_ica.sh;
    % end
    % 
    %  % time mix only
    % if residualnoise
    %         load('/home/devv/Exp/SIM/ITAB-sim/0_raw/residual_ica.mat');
    %         residual_ica.residual_ica.:,1:301900);
    %         rvec = randperm(301900);
    %         if  residualshuffle == 2
    %             residual_ica.sh = residual_ica.
    %             for ch = 1:size(residual_ica.1)
    %                 svec = residual_ica.ch,:);
    %                 residual_ica.sh(ch,:) = svec(rvec);
    %             end
    %         end
    %     residual_ica.= residual_ica.sh;
    % end


if ~exist('n_sources')
        n_sources = length(loc.ROI);
end
n_conn = length(conn(:,1));

if scansim.createdata

    if residualnoise
        switch  residualshuffle
            case 0 % unshuffled
                load('/home/devv/Exp/SIM/ITAB-sim/0_raw/residual_ica.mat');
            case 1 % each channel shuffled separately
                load('/home/devv/Exp/SIM/ITAB-sim/0_raw/residual_ica.sigmix_chmix.mat');
            case 2 % all channels shuffled the same way
                load('/home/devv/Exp/SIM/ITAB-sim/0_raw/residual_ica.sigmix.mat');
        end
    end

    if ver == 0
        % Sara's signals with her conn
        ss(:,:,1) = [sigx(55,:); sigy(55,:); sigz(55,:)];
        ss(:,:,2) = [sigx(631,:); sigy(631,:); sigz(631,:)];
        ss(:,:,3) = [sigx(402,:); sigy(402,:); sigz(402,:)];
        ss(:,:,4) = [sigx(499,:); sigy(499,:); sigz(499,:)];
    else
        % Sara's signals shuffled - no base connectivity
        s1 = [sigx(55,:); sigy(55,:); sigz(55,:)];    %signals for paricular centroids / ROIs
        s2 = [sigx(631,:); sigy(631,:); sigz(631,:)];
        s3 = [sigx(402,:); sigy(402,:); sigz(402,:)];
        s4 = [sigx(499,:); sigy(499,:); sigz(499,:)];
        r1=[1:75475];       % timewindows to be shuffled
        r2=[75476:150950];
        r3=[150951:226425];
        r4=[226426:301900];
        ss(:,:,1)=[s1(:,r1) s1(:,r2) s1(:,r3) s1(:,r4)];    %shuffle dignals according to the windows defined above
        ss(:,:,2)=[s2(:,r2) s2(:,r3) s2(:,r4) s2(:,r1)];
        ss(:,:,3)=[s3(:,r3) s3(:,r4) s3(:,r1) s3(:,r2)];
        ss(:,:,4)=[s4(:,r4) s4(:,r1) s4(:,r2) s4(:,r3)];
    end

    ss(:,:,1)=ss(:,:,1)*3; %increasing power of ss(:,:,1) i ss(:,:,2), which were signif lower originally
    ss(:,:,2)=ss(:,:,2)*3;

    n_sam = length(ss(:,:,1));

    % ADD A PINCH OF CONNECTIVITY

    ss_org = ss;

    ss_shift = zeros(3,n_sam,n_sources);
    mix_sum = zeros(n_sources);


    for i = 1:n_conn

        i_0 = conn(i,1);
        i_f = conn(i,2);

        shift_ms = conn(i,3); % ms
        mixint = conn(i,4);

        shift_sam = round(shift_ms * fsin / 1000);

        ssi0rolled = ss_org(:,1:n_sam - shift_sam,i_0);
        ss_shift(:,:,i_f) = ss_shift(:,:,i_f) + [zeros(3,shift_sam) ssi0rolled*mixint];
        mix_sum(i_f) = mix_sum(i_f) + mixint;

    end


    for i = 1:n_sources

        ss(:,:,i) = (1-mix_sum(i))*ss(:,:,i) + ss_shift(:,:,i);

    end

end

% -----------------------------------------------------


conn_name = '_[';

for i = 1:length(conn(:,1))
    conn_name = append(conn_name, '[');
    for j = 1:length(conn(1,:))
        conn_name = append(conn_name, '_', string(conn(i,j)));
    end
    conn_name = append(conn_name, ']_');
end

simName = append('S', num2str(ver, '%03d'), '_', mat2str(n_sources), char(conn_name), ']');


%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

if scansim.createdata


    for i = 1:n_sources
        loc.ROI(i).sig = ss(:,:,i);   % realistic brain sigs
    end

    srcsig =[];
    siglen = length(ss(:,:,1));

    % checking for centroid index and dipoles within the sphere
    for i = 1:n_sources
        dist = ( (sourcemodel_indiv_acpc.pos(:,1) - loc.ROI(i).pos(1)).^2 + (sourcemodel_indiv_acpc.pos(:,2) - loc.ROI(i).pos(2)).^2 + (sourcemodel_indiv_acpc.pos(:,3) - loc.ROI(i).pos(3)).^2 ).^0.5;
        dist = [(1:length(sourcemodel_indiv_acpc.pos))', dist];
        if scansim.roiradius
            fitinsideind{i} = dist( find(dist(:,2)<=scansim.roiradius)',:);
        end
        [~, minind] = min(dist(:,2));
        loc.ROI(i).pos = sourcemodel_indiv_acpc.pos(minind,:);
        loc.ROI(i).ind = minind;  % centroid index
    end

    %%% simulated MEG signal

    lfd = sourcemodel_indiv_acpc.leadfield;
    lfx = zeros(143,length(lfd)); lfy=zeros(143,length(lfd)); lfz=zeros(143,length(lfd));
    for s = 1:length(lfd)   % iteration on dipoles
        if ~isempty(lfd{s})
            lfx(:,s) = lfd{s}(:,1);
            lfy(:,s) = lfd{s}(:,2);
            lfz(:,s) = lfd{s}(:,3);
        else
            lfx(:,s) = zeros(143,1); %outside sources
            lfy(:,s) = zeros(143,1);
            lfz(:,s) = zeros(143,1);
        end
    end

    sigsrcvolx = zeros(length(lfd),siglen);
    sigsrcvoly = zeros(length(lfd),siglen);
    sigsrcvolz = zeros(length(lfd),siglen);   % original Fs source sig [src x samples]


    % ------------------------------------------------------------
    % Embed ScenarioConfig ROI signals into the source volume.
    %
    % The historical implementation below was commented out, which
    % left sigsrcvolx/y/z equal to zero and therefore produced an
    % all-zero sensor signal after leadfield projection.
    % ------------------------------------------------------------

    srcsig = zeros(n_sources, siglen);

    for i = 1:n_sources

        % Keep the first principal component for diagnostics / truth
        % comparison, independent of how the 3-D signal is embedded.
        [~, score] = pca(loc.ROI(i).sig');
        loc.ROI(i).sigpc = score(:,1)';
        srcsig(i,:) = loc.ROI(i).sigpc;

        useSphere = scansim.roiradius > 0 && ...
            exist('sc_power_distance','file') == 2 && ...
            ~isempty(fitinsideind{i});

        if useSphere

            dipIdx = fitinsideind{i}(:,1);
            dipDist = fitinsideind{i}(:,2);

            scaling_factor = ...
                sc_power_distance(dipDist, scansim.roiradius);

            for q = 1:numel(dipIdx)

                d = dipIdx(q);
                w = scaling_factor(q);

                sigsrcvolx(d,:) = loc.ROI(i).sig(1,:) * w;
                sigsrcvoly(d,:) = loc.ROI(i).sig(2,:) * w;
                sigsrcvolz(d,:) = loc.ROI(i).sig(3,:) * w;

            end

        else

            % Robust fallback: put the source at the nearest dipole.
            d = loc.ROI(i).ind;

            sigsrcvolx(d,:) = loc.ROI(i).sig(1,:);
            sigsrcvoly(d,:) = loc.ROI(i).sig(2,:);
            sigsrcvolz(d,:) = loc.ROI(i).sig(3,:);

        end

    end

    fprintf('Embedded %d ROI source signals into source volume.\n', ...
        n_sources);
    fprintf('Source-volume nnz: x=%d y=%d z=%d\n', ...
        nnz(sigsrcvolx), nnz(sigsrcvoly), nnz(sigsrcvolz));


    % for i = 1:n_sources
    % 
    %     if parcelnoise
    % 
    %         varsigx = var(loc.ROI(i).sig(1,:));
    %         varsigy = var(loc.ROI(i).sig(2,:));
    %         varsigz = var(loc.ROI(i).sig(3,:));
    % 
    %         varsig = varsigx + varsigy + varsigz;
    % 
    %         scansim.parcelnoisex  = randn(1,siglen);
    %         scansim.parcelnoisey  = randn(1,siglen);
    %         scansim.parcelnoisez  = randn(1,siglen);
    % 
    %         varpnx = var(scansim.parcelnoisex); varpny = var(scansim.parcelnoisey); varpnz = var(scansim.parcelnoisez);
    % 
    %         varpn = varpnx + varpny + varpnz;
    % 
    %         sc = parcelnoise / 100 * (varsig / varpn);
    % 
    % 
    %         disptxt = ['parcel noise to sig: ' num2str(sc*varpnx/varsigx) ' ' num2str(sc*varpny/varsigy) ' ' num2str(sc*varpnz/varsigz)];
    %         disp(disptxt);
    % 
    %         loc.ROI(i).sig(1,:) = loc.ROI(i).sig(1,:) + sc * scansim.parcelnoisex;
    %         loc.ROI(i).sig(2,:) = loc.ROI(i).sig(2,:) + sc * scansim.parcelnoisey;
    %         loc.ROI(i).sig(3,:) = loc.ROI(i).sig(3,:) + sc * scansim.parcelnoisez;
    % 
    %     else
    %         disp('parcel noise disabled');
    %     end
    % 
    % 
    %     if scansim.roiradius
    % 
    %         scaling_factor = sc_power_distance(fitinsideind{i}(:,2), scansim.roiradius);
    % 
    %         for s = 1:length(fitinsideind{i})
    % 
    %             sigsrcvolx(fitinsideind{i}(s),:) = loc.ROI(i).sig(1,:) * scaling_factor(s);  %ind - index of active source
    %             sigsrcvoly(fitinsideind{i}(s),:) = loc.ROI(i).sig(2,:) * scaling_factor(s);  %added scaled noise and scaling by a dist from the centroid
    %             sigsrcvolz(fitinsideind{i}(s),:) = loc.ROI(i).sig(3,:) * scaling_factor(s);
    %         end
    % 
    %     else  % put the signal to the single, closest dipole (r=0)
    % 
    %         sigsrcvolx( loc.ROI(i).ind, :) = loc.ROI(i).sig(1,:);  %ind - index of active source
    %         sigsrcvoly( loc.ROI(i).ind, :) = loc.ROI(i).sig(2,:);
    %         sigsrcvolz( loc.ROI(i).ind, :) = loc.ROI(i).sig(3,:);
    %     end
    % 
    %     % PCA
    %     [coe, sco] = pca(loc.ROI(i).sig');
    %     loc.ROI(i).sigpc = sco(:,1)';   % 1st principal component
    %     srcsig = [srcsig; loc.ROI(i).sigpc];
    % end



    if figs
        speor = pwelch(srcsig', 2000, 200, [1:50], 1024);  % sig win overl
        figure ('visible', 'on', 'DefaultAxesFontSize',12);
        plot(speor, 'LineWidth', 4);
        legend (loc.ROI(1).name, loc.ROI(2).name, loc.ROI(3).name, loc.ROI(4).name)
        simNameUS = strrep(simName, '_', '-');
        title(['ROI sources spectra ; ' simNameUS]);
    end

    % simx = zeros(143,301902); simy = zeros(143,301902); simz = zeros(143,301902);
    simx = lfx * sigsrcvolx;
    simy = lfy * sigsrcvoly;
    simz = lfz * sigsrcvolz;
    sim = simx + simy + simz;  % final reconstruction
    sim=sim(:,1:301900);

    if whnoise
        noise = rand(143,301900);
        vsig01 = var(sim(1,:));
        vsig50 = var(sim(50,:));
        addnoise = noise  * sqrt(whnoise * vsig01 * 0.01 / var(noise(1,:)));   %scaling resnoise
                sim=sim+addnoise;
                
        vnoise01 = var(addnoise(1,:));
        vnoise50 = var(addnoise(50,:));
        vsignoise01 = var(sim(1,:));
        vsignoise50 = var(sim(50,:));
        % disptxt = ['residual noise to sig [sens 1 50 99]: ' num2str( var(addresnoise(1,:))/var(sim(1,:)) ) ' ' num2str( var(addresnoise(50,:))/var(sim(50,:)) )  ' ' num2str( var(addresnoise(99,:))/var(sim(99,:)) ) ];
        disptxt = ['uniform noise to sig [sens 1 sens 50]: ' num2str( vnoise01/vsignoise01 ) ' ' num2str(  vnoise50/vsig50 )  ];
        disp(disptxt);
    end

    if gaussnoise
        noise = randn(143,301900);
        vsig01 = var(sim(1,:));
        vsig50 = var(sim(50,:));
        addnoise = noise  * sqrt(gaussnoise * vsig01 * 0.01 / var(noise(1,:)));   %scaling resnoise
                sim=sim+addnoise;
                
        vnoise01 = var(addnoise(1,:));
        vnoise50 = var(addnoise(50,:));
        vsignoise01 = var(sim(1,:));
        vsignoise50 = var(sim(50,:));
        % disptxt = ['residual noise to sig [sens 1 50 99]: ' num2str( var(addresnoise(1,:))/var(sim(1,:)) ) ' ' num2str( var(addresnoise(50,:))/var(sim(50,:)) )  ' ' num2str( var(addresnoise(99,:))/var(sim(99,:)) ) ];
        disptxt = ['gaus noise to sig [sens 1 sens 50]: ' num2str( vnoise01/vsignoise01 ) ' ' num2str(  vnoise50/vsig50 )  ];
        disp(disptxt);
    end

    if residualnoise
        vsig01 = var(sim(1,:));
        vsig50 = var(sim(50,:));
        % addresnoise = residual_ica.* sqrt(var(residual_ica.1,:))/var(sim(1,:))) * 200000 * sqrt(residualnoise);
        % addresnoise = residual_ica. * sqrt(residualnoise * vsig01 * 0.01 / var(residual_ica.1,:)));   %scaling resnoise
        sim=sim+addresnoise;
        vnoise01 = var(addresnoise(1,:));
        vnoise50 = var(addresnoise(50,:));
        vsignoise01 = var(sim(1,:));
        vsignoise50 = var(sim(50,:));
                % disptxt = ['residual noise to sig [sens 1 50 99]: ' num2str( var(addresnoise(1,:))/var(sim(1,:)) ) ' ' num2str( var(addresnoise(50,:))/var(sim(50,:)) )  ' ' num2str( var(addresnoise(99,:))/var(sim(99,:)) ) ];
        disptxt = ['residual noise to sig [sens 1 sens 50]: ' num2str( vnoise01/vsignoise01 ) ' ' num2str(  vnoise50/vsig50 )  ];
        disp(disptxt);
    end

    % if residualnoise == 100
    %     vsig01 = var(sim(1,:));
    %     vsig50 = var(sim(50,:));
    %     % addresnoise = residual_ica.* sqrt(var(residual_ica.1,:))/var(sim(1,:))) * 200000 * sqrt(residualnoise);
    % 
    %       if  residualshuffle == 1
    %             residual_ica.sh = residual_ica.
    %             for ch = 1:size(residual_ica.1)
    %                 rvec = randperm(301900);
    %                 svec = residual_ica.ch,:);
    %                 residual_ica.sh(ch,:) = svec(rvec);
    %             end
    %                             residual_ica.= residual_ica.sh;
    % 
    %         end
    % 
    %     addresnoise = residual_ica. ;   %scaling resnoise
    %     sim=addresnoise;
    %     vnoise01 = var(addresnoise(1,:));
    %     vnoise50 = var(addresnoise(50,:));
    %     vsignoise01 = var(sim(1,:));
    %     vsignoise50 = var(sim(50,:));
    %             % disptxt = ['residual noise to sig [sens 1 50 99]: ' num2str( var(addresnoise(1,:))/var(sim(1,:)) ) ' ' num2str( var(addresnoise(50,:))/var(sim(50,:)) )  ' ' num2str( var(addresnoise(99,:))/var(sim(99,:)) ) ];
    %     disptxt = ['residual noise to sig [sens 1 sens 50]: ' num2str( vnoise01/vsignoise01 ) ' ' num2str(  vnoise50/vsig50 )  ];
    %     disp(disptxt);
    % end

end

%% figs
if figs
    % sig on selected sensor 55
    spesim = pwelch(sim(55,:)', 2000, 200, [1:150], 1024);
    figure('visible', 'on');
    plot(spesim, 'LineWidth', 4);
    title('sample sensor spectrum');

    % plot ROIs
    figure('visible', 'on');
    ft_plot_mesh(sourcemodel_indiv_acpc, 'vertexcolor', [0.1 0.1 0.1] ,'facecolor', [0.9 0.9 0.9], 'facealpha', 0.1, 'edgecolor', 'none')
    camlight
    lighting gouraud
    hold on;
    for i = 1:length(loc.ROI)
        x(i)=loc.ROI(i).pos(1);
        y(i)=loc.ROI(i).pos(2);
        z(i)=loc.ROI(i).pos(3);
        t{i}=loc.ROI(i).name;
    end
    loctbl = table(x,y,z);
    plot3(x,y,z,'o', 'MarkerSize',14, 'MarkerFaceColor','red');
    text(x+2,y+2,z+2,t, 'FontSize', 20)

    % sourceplot
    if scansim.roiradius
        figure('visible', 'on');
        ft_plot_mesh(sourcemodel_indiv_acpc, 'facecolor', [0.9 0.9 0.9], 'facealpha', 0.1, 'edgecolor', 'none')
        camlight
        lighting gouraud
        hold on;
        colset = {'red', 'green', 'blue', 'yellow', 'magenta'};
        for s =  1:length(loc.ROI)
            srcind(1:length(fitinsideind{1,s}(:,1)),s) = fitinsideind{1,s}(:,1);
            clear x y z t table
            for i = 1:length(srcind(:,s))
                if srcind(i,s)   % fit ind are padded with 0, which should be skipped
                    x(i)=sourcemodel_indiv_acpc.pos(srcind(i,s),1);
                    y(i)=sourcemodel_indiv_acpc.pos(srcind(i,s),2);
                    z(i)=sourcemodel_indiv_acpc.pos(srcind(i,s),3);
                    t{i}='';
                end
            end
            loctbl = table(x,y,z);
            plot3(x,y,z,'o', 'MarkerSize',14, 'MarkerFaceColor', colset{s});
        end
    end

end

%% save

simFolder = fullfile(string(scansim.outputRoot), string(simName));

saveFolder = fullfile(simFolder, '0_SIMSTUFF');
if ~exist(saveFolder); mkdir(saveFolder); end


if scansim.createdata


%     save(fullfile(saveFolder, 'multin_srcsig.mat'), 'srcsig');
save(fullfile(saveFolder, char(simSubject + "_sim.mat")), 'sim');  % simulated forward data
save(fullfile(saveFolder, char(simSubject + "_src.mat")), 'srcsig');  % src signals
save(fullfile(saveFolder, 'loc_roi.mat'), 'loc');  % roi locations

disp('--------- SIM DATA SAVED ----------');
disp(simName);

else
disp('--------- SIM DATA previously saved. SKIPPING ----------');
disp(simName);


end


if savevolsig  % downsample and save oryginal vol source signal

    fsdown = fsin/fsout;
    srcind = [];
    for i = 1:length(fitinsideind)
        srcind = [srcind; fitinsideind{i}(:,1)];
    end

    sigsrcvolxdw = zeros(size(sigsrcvolx,1), round(size(sigsrcvolx,2)/fsdown));
    sigsrcvolydw = zeros(size(sigsrcvolx,1), round(size(sigsrcvolx,2)/fsdown));
    sigsrcvolzdw = zeros(size(sigsrcvolx,1), round(size(sigsrcvolx,2)/fsdown));

    disp('downsampling original vol signal...');

    for s = 1:length(srcind)
        i = srcind(s);
        sigsrcvolxdw(i,:) = decimate(sigsrcvolx(i,:), fsdown, 'fir');
        sigsrcvolydw(i,:) = decimate(sigsrcvoly(i,:), fsdown, 'fir');
        sigsrcvolzdw(i,:) = decimate(sigsrcvolz(i,:), fsdown, 'fir');

    end
    sigsrcvolx = sigsrcvolxdw;
    sigsrcvoly = sigsrcvolydw;
    sigsrcvolz = sigsrcvolzdw;

    disp('saving downsampled vol signal...');
    save(fullfile(saveFolder, 'mrtlne88_0101_volory.mat'), 'sigsrcvolx', 'sigsrcvoly', 'sigsrcvolz');  % src signals
end





%
%
% figure ('visible', 'on')
% for i = 1:length(loc.ROI); x(i)=loc.ROI(i).pos(1); y(i)=loc.ROI(i).pos(2); z(i)=loc.ROI(i).pos(3); t{i}=loc.ROI(i).name; end
% loctbl = table(x,y,z);
% plot3(x,y,z,'o', 'MarkerSize',10, 'MarkerFaceColor','red');
% hold on;
% for i = 1:length(loc.ROI); x(i)=loc.ROI(i).pos(1); y(i)=loc.ROI(i).pos(2); z(i)=loc.ROI(i).pos(3); t{i}=loc.ROI(i).name; end
% loctbl = table(x,y,z);
% plot3(x,y,z,'o', 'MarkerSize',10, 'MarkerFaceColor','green');
% hold on;
% ft_plot_headmodel(headmodel_indiv_acpc, 'facecolor', 'cortex', 'edgecolor', 'none'); alpha 0.05; camlight;
% hold on;
% ft_plot_mesh(sourcemodel_indiv_acpc); alpha 0.2; camlight;
%
end