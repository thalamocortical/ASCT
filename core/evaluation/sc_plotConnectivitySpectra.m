function sc_plotConnectivitySpectra( ...
    SRC,LC,UNC,roi,f,outDir,figureTitle)

roi = string(roi(:));
n = numel(roi);

assert(isequal(size(SRC),size(LC),size(UNC)));
assert(size(SRC,1)==n);
assert(numel(f)==size(SRC,3));

mask = repmat(~eye(n),1,1,numel(f));

ymax = max([SRC(mask);LC(mask);UNC(mask)]);

modes = ["independent_scale","common_scale"];

for mode = 1:2

    fig = figure('Visible','off','Color','w', ...
        'Position',[100 100 1600 1150]);

    tl = tiledlayout(n,n, ...
        'TileSpacing','compact','Padding','compact');

    for i = 1:n
        for j = 1:n

            ax = nexttile(tl);

            if i==j
                axis(ax,'off');
                title(ax,roi(i));
                continue
            end

            plot(ax,f,squeeze(SRC(i,j,:)), ...
                'k','LineWidth',1.8);

            hold(ax,'on');

            plot(ax,f,squeeze(UNC(i,j,:)), ...
                '--','Color',[0.85 0.5 0.05], ...
                'LineWidth',1.4);

            plot(ax,f,squeeze(LC(i,j,:)), ...
                'r','LineWidth',1.4);

            grid(ax,'on');
            xlim(ax,[f(1) f(end)]);

            if mode==2 && ymax>0
                ylim(ax,[0 1.05*ymax]);
            end

            title(ax,"Row: "+roi(i)+" | Col: "+roi(j));

            if i==1 && j==2
                legend(ax,{'SRC','MNE-unc','MNE-lc'}, ...
                    'Location','best');
            end

            if i==n
                xlabel(ax,'Frequency [Hz]');
            end

            if j==1
                ylabel(ax,'NDTF');
            end
        end
    end

    title(tl,figureTitle);

    savefig(fig,fullfile(outDir,modes(mode)+".fig"));

    exportgraphics(fig, ...
        fullfile(outDir,modes(mode)+".png"), ...
        'Resolution',200);

    close(fig);

end
end
