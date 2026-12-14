function varargout=mmcmd(action,varargin)
% MMCMD  Inspect and create MMULTAR batch command files.
%
%   A command file (usually *.cmd) holds one line per data file, with the 46
%   parameters that BATCH_PROCESS_MULTAR passes to MULTAR1M.  The lines are
%   comma separated, the file name, the description file and the channel
%   selection are quoted, and lines starting with a percent sign are comments.
%   Written by hand such a line is hard to read and easy to get wrong; this
%   utility
%   prints it in words and builds it from a parameter structure.
%
%   mmcmd                       short usage summary
%   mmcmd('fields')             list all 46 parameters, defaults, descriptions
%   mmcmd('check')              verify this table against BATCH_PROCESS_MULTAR
%
%   mmcmd(file)                 print the parameters of every line of FILE
%   mmcmd('show',file)          the same
%   mmcmd('show',file,n)        only line(s) n
%   mv=mmcmd('read',file)       the lines as a structure array
%
%   mv=mmcmd('default')         structure with the default parameter set
%   mmcmd('write',file,mv)      create FILE from MV (overwrites)
%   mmcmd('add',file,mv)        append MV to FILE
%
%   MV may be a single structure or a structure array, one element per data
%   file.  Fields that are missing are filled in from the defaults, so a
%   partial structure is enough:
%
%       mv=mmcmd('default');
%       mv.fname='dane.dat'; mv.chans=5; mv.fsamp=128; mv.pord=7;
%       mmcmd('write','moje.cmd',mv);
%
%   Fields of MV that are not part of the file format (DIAGNOST, OPISY, the
%   working fields added by MULTAR1M) are ignored without a warning.
%
%   A parameter with no value - two commas in a row in the file - means "not
%   given" and reads back as [], not as 0; an empty field of MV is written the
%   same way.  Integer (%%d) fields cannot hold NaN, so for them an omitted
%   value still arrives as 0; every parameter where emptiness carries a
%   meaning (chans, recl, ntrls, winlen, winnum, pord ...) is read as %%f and
%   keeps it.  A plain 0 in the five size fields is still taken as "not
%   given", the way BATCH_PROCESS_MULTAR and SAVE_BAT_LINE have always
%   written it.
%
%   See also MMCMD_FIELDS, BATCH_PROCESS_MULTAR, SAVE_BAT_LINE, MULTAR1M.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if nargin<1
    usage_text;
    return
end
if ~ischar(action)
    error('mmcmd:badAction','the first argument must be an action name or a file name');
end

known={'help','fields','check','show','read','default','write','add'};
if ~any(strcmpi(action,known))
    % mmcmd('plik.cmd') - the file name may be given alone
    varargin=[{action} varargin];
    action='show';
end

switch lower(action)
    case 'help'
        usage_text;
    case 'fields'
        list_fields;
    case 'check'
        ok=check_format;
        if nargout>0, varargout{1}=ok; end
    case 'default'
        varargout{1}=default_mv;
    case 'read'
        varargout{1}=read_cmd(varargin{1});
    case 'show'
        mv=read_cmd(varargin{1});
        if numel(varargin)>1, sel=varargin{2}; else sel=1:numel(mv); end
        show_cmd(mv,varargin{1},sel);
    case 'write'
        n=write_cmd(varargin{1},varargin{2},'wt');
        fprintf('mmcmd: %d line(s) written to %s\n',n,varargin{1});
    case 'add'
        n=write_cmd(varargin{1},varargin{2},'at');
        fprintf('mmcmd: %d line(s) appended to %s\n',n,varargin{1});
end

%--------------------------------------------------------------------------
function usage_text
fprintf('\n MMCMD - MMULTAR batch command files\n\n');
fprintf('   mmcmd(''fields'')          list the 46 parameters with their defaults\n');
fprintf('   mmcmd(''check'')           verify the table against BATCH_PROCESS_MULTAR\n');
fprintf('   mmcmd(file)              print what is written in a command file\n');
fprintf('   mv=mmcmd(''read'',file)    read it into a structure array\n');
fprintf('   mv=mmcmd(''default'')      a structure with the default values\n');
fprintf('   mmcmd(''write'',file,mv)   create a command file\n');
fprintf('   mmcmd(''add'',file,mv)     append one more line\n\n');
fprintf('   help mmcmd               for details\n\n');

%--------------------------------------------------------------------------
function list_fields
F=mmcmd_fields;
fprintf('\n MMULTAR command file: %d fields per line, comma separated\n\n',numel(F));
fprintf('  %-3s %-15s %-8s %s\n','no','name','default','description');
fprintf('  %s\n',repmat('-',1,96));
for i=1:numel(F)
    fprintf('  %-3d %-15s %-8s %s\n',i,F(i).name,val2str(F(i).default),F(i).descr);
end
fprintf('\n  Quoted in the file: fname, descfil, chansel.  Comment lines start with %%.\n');
fprintf('  Not stored in the file: diagnost (batch runs use its default).\n\n');

%--------------------------------------------------------------------------
function ok=check_format
% Compare the table with the TEXTSCAN format string of BATCH_PROCESS_MULTAR,
% so that a change on one side cannot pass unnoticed.
F=mmcmd_fields;
mine=[F.read];
ok=1;
w=which('batch_process_multar');
if isempty(w)
    fprintf('mmcmd: batch_process_multar not found on the path, nothing to compare\n');
    ok=-1;
    return
end
% read line by line: the file holds non-ASCII characters in its comments,
% which some versions refuse to pass through REGEXP in one piece
fid=fopen(w,'rt');
theirs='';
while 1
    ln=fgetl(fid);
    if ~ischar(ln), break; end
    ln(ln>127)='?';
    if isempty(strfind(ln,'textscan')), continue; end
    tok=regexp(ln,'''(%[^'']*)''','tokens','once');
    if ~isempty(tok), theirs=tok{1}; break; end
end
fclose(fid);
if isempty(theirs)
    fprintf('mmcmd: no textscan format found in %s\n',w);
    ok=-1;
    return
end
if strcmp(mine,theirs)
    fprintf('mmcmd: format agrees with batch_process_multar (%d fields)\n',numel(F));
else
    ok=0;
    fprintf('mmcmd: FORMAT MISMATCH with %s\n',w);
    fprintf('  mmcmd_fields          : %s  (%d fields)\n',mine,numel(F));
    fprintf('  batch_process_multar  : %s  (%d fields)\n',theirs,numel(theirs)/2);
end

%--------------------------------------------------------------------------
function mv=default_mv
F=mmcmd_fields;
for i=1:numel(F)
    mv.(F(i).name)=F(i).default;
end

%--------------------------------------------------------------------------
function mv=read_cmd(fname)
F=mmcmd_fields;
fid=fopen(fname,'rt');
if fid<0
    error('mmcmd:cannotOpen','cannot open command file "%s"',fname);
end
% EmptyValue NaN, not 0: a field left out (two commas in a row) means "not
% given" and has to come back as [], which a 0 cannot be told apart from.
% The %d conversions cannot carry NaN, so for those an omitted field still
% arrives as 0; only the %f fields distinguish the two cases.
C=textscan(fid,[F.read],'Delimiter',',','EmptyValue',NaN,'CommentStyle','%');
fclose(fid);

len=zeros(1,numel(C));
for i=1:numel(C), len(i)=size(C{i},1); end
n=min(len);
if max(len)>n
    warning('mmcmd:shortLine',...
        ['the last line of "%s" has fewer than %d fields and was skipped ' ...
         '(%d complete line(s) read)'],fname,numel(F),n);
end
if n==0
    mv=repmat(default_mv,0,1);
    return
end

mv=repmat(default_mv,n,1);
for k=1:n
    for i=1:numel(F)
        v=C{i};
        if iscell(v)
            val=v{k};
            if ~ischar(val), val=''; end
        else
            val=double(v(k));   % %d gives int32; double keeps the arithmetic sane
        end
        mv(k).(F(i).name)=val;
    end
    % An omitted field is NaN (see above) and becomes [] everywhere.  A written
    % 0 keeps its value, except in the five fields where BATCH_PROCESS_MULTAR
    % itself reads 0 as "not given" - older files, and SAVE_BAT_LINE, write 0
    % there instead of leaving the field empty.
    for i=1:numel(F)
        nm=F(i).name;
        v=mv(k).(nm);
        if isnumeric(v) && ~isempty(v) && isnan(v)
            mv(k).(nm)=[];
        end
    end
    for nm={'chans','recl','ntrls','winlen','winnum'}
        if isequal(mv(k).(nm{1}),0), mv(k).(nm{1})=[]; end
    end
end

%--------------------------------------------------------------------------
function n=write_cmd(fname,mv,mode)
F=mmcmd_fields;
if iscell(mv), mv=[mv{:}]; end
if ~isstruct(mv)
    error('mmcmd:badStruct','the parameters must be given as a structure or a structure array');
end
n=numel(mv);
d=default_mv;

fid=fopen(fname,mode);
if fid<0
    error('mmcmd:cannotOpen','cannot open "%s" for writing',fname);
end
for k=1:n
    for i=1:numel(F)
        nm=F(i).name;
        if isfield(mv(k),nm) && ~isempty(mv(k).(nm))
            v=mv(k).(nm);
        elseif isfield(mv(k),nm) && isempty(mv(k).(nm))
            v=[];           % explicitly empty: the file stores 0 / ""
        else
            v=d.(nm);
        end
        fprintf(fid,'%s',fmt_value(F(i),v,k));
        if i<numel(F), fprintf(fid,','); end
    end
    fprintf(fid,'\n');
    if ~isfield(mv(k),'fname') || isempty(mv(k).fname)
        warning('mmcmd:noName','line %d has an empty data file name',k);
    elseif exist(mv(k).fname,'file')~=2
        warning('mmcmd:noFile','line %d: data file "%s" not found',k,mv(k).fname);
    end
end
fclose(fid);

%--------------------------------------------------------------------------
function s=fmt_value(f,v,k)
% A value that is not given is written as nothing at all, so that the field
% shows up in the file as two commas in a row and reads back as [].  Writing 0
% instead would be a value like any other.
if isempty(v) || (isnumeric(v) && numel(v)==1 && isnan(v))
    s='';
    return
end
switch f.kind
    case 'text'
        if ~ischar(v)
            error('mmcmd:badText','line %d: %s must be a string',k,f.name);
        end
        s=['"' v '"'];
    case 'int'
        if ~isnumeric(v) || numel(v)~=1
            error('mmcmd:badNumber','line %d: %s must be a single number',k,f.name);
        end
        if v~=round(v)
            warning('mmcmd:rounded','line %d: %s = %g rounded to %d',k,f.name,v,round(v));
        end
        s=sprintf('%d',round(v));
    case 'real'
        if ~isnumeric(v) || numel(v)~=1
            error('mmcmd:badNumber','line %d: %s must be a single number',k,f.name);
        end
        s=sprintf('%g',v);
end

%--------------------------------------------------------------------------
function show_cmd(mv,fname,sel)
FORMATS={'float32','int16','int32','float64','ASCII','MAT file'};
METHODS={'correlation (Yule-Walker)','modified correlation','covariance',...
         'LWR lattice'};
PLEV=[99 95 90 75];
fprintf('\n--- MMULTAR command file: %s ---\n',fname);
fprintf('%d line(s)\n',numel(mv));
sel=sel(sel>=1 & sel<=numel(mv));
for k=sel(:)'
    m=mv(k);
    fprintf('\n[%d] %s\n',k,m.fname);
    if isempty(m.descfil), df='-'; else df=m.descfil; end
    fprintf('  data      : format %d (%s), description file %s\n',...
        nz(m.format),pick(FORMATS,m.format),df);
    fprintf('  size      : %s channel(s) x %s point(s) x %s trial(s), channels used "%s"\n',...
        val2str(m.chans,'from file'),val2str(m.recl,'from file'),...
        val2str(m.ntrls,'from file'),m.chansel);
    fprintf('  frequency : sampling %g Hz, results from %g to %g Hz\n',...
        nz(m.fsamp),nz(m.fstart),nz(m.fend));
    if isempty(m.pord) || m.pord<1
        po='estimated automatically';
    else
        po=sprintf('%d',m.pord);
    end
    if m.trial_mode, tm='every trial separately'; else tm='one model for all trials'; end
    fprintf('  model     : order %s, estimator %d (%s), %s\n',...
        po,nz(m.method),pick(METHODS,m.method),tm);
    if isempty(m.winlen) || m.winlen==0
        fprintf('  windows   : whole record, no short-time analysis\n');
    else
        fprintf('  windows   : length %d, shift %d, number %s\n',...
            nz(m.winlen),nz(m.winshf),val2str(m.winnum,'as many as fit'));
    end
    nrm={};
    if m.norm0, nrm{end+1}='mean removed'; end
    if m.norm1, nrm{end+1}='divided by std'; end
    if m.norm2, nrm{end+1}='divided by the mean over trials'; end
    if isempty(nrm), nrm={'none'}; end
    fprintf('  normalize : %s\n',strjoin_(nrm,', '));
    if m.baseln
        fprintf('  baseline  : on, %d surrogate repetitions, level %s%%\n',...
            nz(m.basenum),val2str(pick(PLEV,m.siglev)));
    else
        fprintf('  baseline  : off\n');
    end
    if m.bootst
        fprintf('  bootstrap : on, %d resamples from a pool of %d, level %s%%\n',...
            nz(m.bootnum),nz(m.bootpool),val2str(pick(PLEV,m.siglev)));
    else
        fprintf('  bootstrap : off\n');
    end
    fprintf('  plot      : %s\n',flaglist(m,{'pDTF','pNDTF','pSpect','pCohs','pdDTF','pPDC','pffDTF'}));
    fprintf('  save      : %s\n',flaglist(m,{'sDTF','sNDTF','sSpect','sCohs','sdDTF','sPDC','sffDTF','sAR'}));
    oth={};
    if m.userange
        oth{end+1}=sprintf('points %d-%d only',nz(m.timerangestart),nz(m.timerangeend));
    end
    if m.savefigs, oth{end+1}='figures saved'; end
    if m.incl_instant, oth{end+1}='instantaneous term included'; end
    if ~isempty(m.pautoflag) && m.pautoflag<0
        oth{end+1}=sprintf('plot maximum fixed at %g',-m.pautoflag);
    elseif ~isempty(m.pautoflag) && m.pautoflag>0
        oth{end+1}=sprintf('plot maximum = %g x data maximum',m.pautoflag);
    end
    if isempty(oth), oth={'-'}; end
    fprintf('  other     : %s\n',strjoin_(oth,', '));
end
fprintf('\n');

%--------------------------------------------------------------------------
function s=flaglist(m,names)
on={};
for i=1:numel(names)
    if ~isempty(m.(names{i})) && m.(names{i})
        on{end+1}=names{i}(2:end);
    end
end
if isempty(on)
    s='nothing';
else
    s=strjoin_(on,', ');
end

%--------------------------------------------------------------------------
function v=nz(v)
% A field that was left out is [], which would silently shift the arguments of
% FPRINTF; show it as NaN instead.
if isempty(v), v=NaN; end

%--------------------------------------------------------------------------
function s=pick(lst,i)
if isnumeric(i) && i>=1 && i<=numel(lst)
    if iscell(lst), s=lst{i}; else s=lst(i); end
else
    s='?';
end

%--------------------------------------------------------------------------
function s=val2str(v,emptytext)
if nargin<2, emptytext='[]'; end
if ischar(v)
    s=['''' v ''''];
elseif isempty(v)
    s=emptytext;
else
    s=num2str(v);
end

%--------------------------------------------------------------------------
function s=strjoin_(c,sep)
% STRJOIN is not available in every MATLAB version this package runs on
s='';
for i=1:numel(c)
    if i>1, s=[s sep]; end
    s=[s c{i}];
end
