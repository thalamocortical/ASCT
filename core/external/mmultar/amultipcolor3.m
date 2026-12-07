function gmax=amultipcolor3(ax1,ax2,ax3,dat,globmin,globmax,stitle,fname,opisy,pautoflag,prfig)
% plot for short-time matrix results, bootstrapped data
% (C) Maciej Kaminski 2012 (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

cla;
axm=[ax1,ax2,ax3];
TITLE_ADD = {'lower percentile','median','upper percentile'};

global Nmap

sz=size(dat);
rows=sz(1);
cols=sz(2);
yrws=sz(3);
xcls=sz(5);
datmat=zeros(rows*yrws+1,cols*xcls+1); % for pcolor
[f_p,f_n,f_e]=fileparts(fname{1});
if pautoflag~=0
    if pautoflag<0
        gmax=-double(pautoflag);
    else
        gmax=find_wyn_maxv(squeeze(dat(:,:,:,3,:)))*double(pautoflag);
    end
else
    gmax=globmax;
end

for grn=1:3
    if ishandle(axm(grn))
        axes(axm(grn));
    end
    axis([0 rows 0 cols])

    for row=1:rows
        for col=1:cols
            datmat(((row-1)*yrws+1):(row*yrws),...
                   ((col-1)*xcls+1):(col*xcls))=squeeze(dat(row,col,yrws:-1:1,grn,:));
        end
    end
    if sum(sum(isnan(datmat)))>0
        line_color='black';
    else
        %line_color='white';  % zmiana
        line_color='black';
    end
    aix=0.5;
    % Cells drawn one by one and inset by half the width of the grid lines,
    % see AMULTIPCOLOR and MULTIGRAPH_MARGIN; with allow=0 the maps end
    % exactly at the edge of the line, leaving no gap.
    axc=gca;
    set(axc,'XLim',[1 cols*xcls+1],'YLim',[1 rows*yrws+1]);
    [mx,my]=multigraph_margin(axc,2,0,xcls,yrws);
    washold=ishold(axc);
    hold(axc,'on');
    for row=1:rows
        for col=1:cols
            cmat=datmat(((row-1)*yrws+1):(row*yrws),((col-1)*xcls+1):(col*xcls));
            cmat(yrws+1,:)=cmat(yrws,:); cmat(:,xcls+1)=cmat(:,xcls);
            xv=linspace((col-1)*xcls+1+mx,col*xcls+1-mx,xcls+1);
            yv=linspace((row-1)*yrws+1+my,row*yrws+1-my,yrws+1);
            surface(xv,yv,zeros(yrws+1,xcls+1),cmat,...
                'FaceColor','flat','EdgeColor','none','Parent',axc);
        end
    end
    if ~washold, hold(axc,'off'); end
    axis ij; caxis([globmin gmax]); colormap(Nmap);
    line('Xdata',[0.5 cols*xcls+0.5]+aix,'Ydata',[rows*yrws+0.5 rows*yrws+0.5]+aix,'Color',line_color,'LineWidth',2); 
    line('Xdata',[0.5 0.5]+aix,'Ydata',[0.5 rows*yrws+0.5]+aix,'Color',line_color,'LineWidth',2); 
    for row=0:rows
        line('Xdata',[0.5 cols*xcls+0.5]+aix,'Ydata',[row*yrws+0.5 row*yrws+0.5]+aix,'Color',line_color,'LineWidth',2); 
        line('Xdata',[row*xcls+0.5 row*xcls+0.5]+aix,'Ydata',[0.5 rows*yrws+0.5]+aix,'Color',line_color,'LineWidth',2); 
    end
    set(gca,'TickDir','out');
    set(gca,'XTick',(0.5*(xcls):(xcls):((cols)*(xcls)))+1,'YTick',(0.5*yrws:yrws:((rows)*yrws))+1);
    if nargin<4
        xtk=cell(1,rows);
        ytk=cell(1,rows);
        for i=1:rows
            xtk{i}=sprintf('%d',i);
            %ytk{i}=sprintf('%d',rows-i+1);
        end
    else
        xtk=cell(1,rows);
        ytk=cell(1,rows);
        xtk(1:min(rows,length(opisy)))=opisy(1:min(rows,length(opisy)));
        %ytk(1:min(rows,length(opisy)))=opisy(1:min(rows,length(opisy)));
    end
    set(gca,'XTickLabel',xtk,'YTickLabel',xtk);
    title(untex([stitle ' [' TITLE_ADD{grn} '] (' f_n f_e ')']));
end
