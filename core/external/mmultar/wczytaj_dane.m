function dat=wczytaj_dane(fname,formt,chans,dlug,trials)
% reads data file
% (C) Maciej Kaminski 2012 (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if any(strcmp(formt,{'MAT file','ASCII'}))
    % An ASCII file is read by LOAD and a MAT file by WHOS and LOAD; both open
    % and close the file themselves, so no handle is taken here and there is
    % nothing to close afterwards.  The file used to be opened for these
    % formats as well, and the early return of the variable selection dialog
    % below left that handle open.
    fid=-1;
    if exist(fname,'file')~=2
        fprintf('Cannot open data file: %s\n',fname);
        dat=[];
        return
    end
else
    fid=fopen(fname,'rb');
    if fid<=0
        fprintf('Cannot open data file: %s\n',fname);
        dat=[];
        return
    end
end
switch formt
    case {'float32','int16','int32','float64'}
        dat=fread(fid,formt);
    case 'ASCII'
        dat=load(fname);
        dat=reshape(dat,dlug,trials,chans);
        dat=permute(dat,[3 1 2]);
    case 'MAT file'
        c=whos('-file',fname);
        if length(c)>1
            [sel,vl] = listdlg('PromptString','Select a variable:',...
                'SelectionMode','single',...
                'ListString',{c.name});
            if vl==0
                dat=[];
                return;
            else
                numv=sel;
            end
        else
            numv=1;
        end
        dat=getfield(load(fname,c(numv).name),c(numv).name);
        %dat=reshape(dat,[chans dlug trials]);
end
if fid>0
    fclose(fid);
end
if nargin<5
    trials=1;
end
%sd=size(dat);
dat=reshape(dat,chans,dlug,trials);
disp(size(dat))