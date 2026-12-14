function narysujWyniki(src,mxd,opis)
% NARYSUJWYNIKI  Plot MMULTAR results, from a matrix or from a result file.
%
%   narysujWyniki(dat)             - plot the result matrix DAT
%   narysujWyniki(dat,mxd)         - with a fixed upper limit of the scale
%   narysujWyniki(dat,mxd,opis)    - with channel labels
%   narysujWyniki(file,...)        - plot everything found in an MMULTAR
%                                    result file (<data>_mout.mat)
%
%   dat   - chans x chans x frq           ordinary results, drawn by SMULTIPLOT
%           chans x chans x frq x wins    short-time results, drawn by
%                                         SMULTIPCOLOR
%   mxd   - upper limit of the colour / vertical scale; 0 or omitted means
%           choose it automatically (see below)
%   opis  - cell array of channel names; taken from MV.OPISY of the file when
%           it is not given.  The names are passed through UNTEX first, so
%           that an underscore or a caret in a channel name is printed as it
%           stands instead of being read as a TeX subscript or superscript
%   file  - name of a file saved by MMULTAR.  Every result array stored in it
%           is drawn in its own window: the ordinary functions (spectrum,
%           cohs, DTF, NDTF, dDTF, PDC, ffDTF), their per trial copies
%           (name_01, name_02 ...) and the bootstrap arrays (name_boot, drawn
%           as the lower and upper percentile).  What cannot be drawn - the
%           model itself (ARs), the diagnostics (ARdiag), the short-time
%           bootstrap arrays - is listed on the screen instead.
%
%   With MXD equal to 0 the scale is chosen the way MMULTAR chooses it: the
%   power spectrum and the non-normalized DTF are scaled to the maximum of the
%   data, the remaining functions to 1, because they are normalized by
%   definition.  For a matrix given directly the maximum of the data is used.
%
%   The function sets the global DCOLOR and FNTSZ when they are empty, so that
%   it can be called without running MMULTAR first.
%
%   See also SMULTIPLOT, SMULTIPCOLOR, PLOT_MULT_AR, PLOT_SMULT_AR.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if nargin<2, mxd=[]; end
if nargin<3, opis={}; end

ensure_globals;

if ischar(src)
    plot_file(src,mxd,opis);
else
    if isempty(mxd), mxd=0; end
    if mxd==0, mxd=max(src(:)); end
    draw_one(src,mxd,untex_names(opis),'','wyniki',0);
end

%--------------------------------------------------------------------------
function ensure_globals
% SMULTIPLOT and SMULTIPCOLOR read these; MMULTAR normally sets them, and
% an empty FNTSZ makes AMULTIGRAPH fail on SET(...,'FontSize',[]).
global dcolor FNTSZ
if isempty(dcolor), dcolor=[0.6 0.6 0.6]; end
if isempty(FNTSZ),  FNTSZ=10; end

%--------------------------------------------------------------------------
function draw_one(dat,mxd,opis,ttl,prf,bootflag)
% One result array in one window.  The fifth argument of SMULTIPLOT and
% SMULTIPCOLOR is a CELL of two strings: AMULTIGRAPH and AMULTIPCOLOR take
% its first element with FILEPARTS, so a plain string fails there.
pfname={prf,''};
if ndims(dat)>3 && ~bootflag
    % short-time results: chans x chans x frq x windows
    smultipcolor(dat,0,mxd,ttl,pfname,opis,0,0);
else
    smultiplot(dat,0,mxd,ttl,pfname,opis,0,[],bootflag,0);
end

%--------------------------------------------------------------------------
function plot_file(fname,mxd,opis)
if exist(fname,'file')~=2
    error('narysujWyniki:noFile','result file "%s" not found',fname);
end
S=load('-mat',fname);
if isempty(opis) && isfield(S,'mv') && isfield(S.mv,'opisy')
    opis=S.mv.opisy;
end
opis=untex_names(opis);
[f_p,f_n]=fileparts(fname);

names=sort(fieldnames(S));
drawn={};
skipped={};
for i=1:numel(names)
    nm=names{i};
    if any(strcmp(nm,{'mv','plev','plev1','plev2'}))
        continue
    end
    v=S.(nm);
    if ~isnumeric(v) || ndims(v)<3
        skipped{end+1}=[nm ' (not a result array)'];
        continue
    end
    [base,kind,trial]=split_name(nm);
    ttl=func_title(base);
    if ~isempty(trial), ttl=[ttl ', trial ' trial]; end
    switch kind
        case 'plain'
            draw_one(v,scale_for(base,mxd,v),opis,ttl,[f_n '_' nm],0);
            drawn{end+1}=nm;
        case 'boot'
            if ndims(v)==4 && size(v,4)==3
                % lower percentile, median, upper percentile -> band
                draw_one(v(:,:,:,[1 3]),scale_for(base,mxd,v(:,:,:,3)),opis,...
                    [ttl ', bootstrap'],[f_n '_' nm],1);
                drawn{end+1}=nm;
            else
                skipped{end+1}=[nm ' (short-time bootstrap, use plot_smultBoot_ar)'];
            end
        case 'base'
            skipped{end+1}=[nm ' (significance baseline, drawn together with its function)'];
        otherwise
            skipped{end+1}=[nm ' (unknown kind)'];
    end
end

fprintf('\n%s: %d result array(s) drawn\n',fname,numel(drawn));
if ~isempty(drawn)
    fprintf('  drawn  : %s\n',join_(drawn,', '));
end
for i=1:numel(skipped)
    if i==1, fprintf('  skipped: %s\n',skipped{i});
    else     fprintf('           %s\n',skipped{i});
    end
end
fprintf('\n');

%--------------------------------------------------------------------------
function [base,kind,trial]=split_name(nm)
% DTF -> DTF/plain, DTF_03 -> DTF/plain/3, DTF_boot -> DTF/boot,
% DTF_base_03 -> DTF/base/3
trial='';
kind='plain';
parts={};
rest=nm;
while 1
    k=strfind(rest,'_');
    if isempty(k), parts{end+1}=rest; break; end
    parts{end+1}=rest(1:k(1)-1);
    rest=rest(k(1)+1:end);
end
base=parts{1};
for i=2:numel(parts)
    p=parts{i};
    if strcmp(p,'boot')
        kind='boot';
    elseif strcmp(p,'base')
        kind='base';
    elseif ~isempty(p) && all(p>='0' & p<='9')
        trial=p;
    end
end

%--------------------------------------------------------------------------
function t=func_title(base)
NAMES={'spectrum','Power spectrum';...
       'cohs','Coherences';...
       'DTF','Normalized DTF';...
       'NDTF','Non-normalized DTF';...
       'dDTF','Direct DTF';...
       'PDC','Partial directed coherence';...
       'ffDTF','Full frequency DTF'};
t=base;
for i=1:size(NAMES,1)
    if strcmp(base,NAMES{i,1})
        t=NAMES{i,2};
        return
    end
end

%--------------------------------------------------------------------------
function m=scale_for(base,mxd,v)
% MMULTAR scales the spectrum and the non-normalized DTF to the data, the
% other functions to 1 - they cannot exceed it.
if ~isempty(mxd) && mxd~=0
    m=mxd;
    return
end
if any(strcmp(base,{'spectrum','NDTF'}))
    m=max(v(:));
else
    m=1;
end
if isempty(m) || ~isfinite(m) || m<=0
    m=1;
end

%--------------------------------------------------------------------------
function opis=untex_names(opis)
% The channel names end up as axes tick labels, which MATLAB passes through
% the TeX interpreter: an underscore would turn the rest of the name into a
% subscript and a caret into a superscript.  UNTEX escapes both, but it works
% on one string at a time, so the cell array has to be walked element by
% element.
if ischar(opis)
    opis=untex(opis);
    return
end
if ~iscell(opis), return; end
for i=1:numel(opis)
    if ischar(opis{i})
        opis{i}=untex(opis{i});
    end
end

%--------------------------------------------------------------------------
function s=join_(c,sep)
s='';
for i=1:numel(c)
    if i>1, s=[s sep]; end
    s=[s c{i}];
end
