function [T,M] = sc_compareConnectivitySpectra(SRC,LC,UNC,roi)
% Compare matched connectivity tensors.
% Inputs must share ROI order and frequency grid.
% This function does not establish trial or frequency alignment.

SRC = double(SRC);
LC = double(LC);
UNC = double(UNC);

assert(isequal(size(SRC),size(LC),size(UNC)), ...
    'ASCT:Spectral:ShapeMismatch', ...
    'Connectivity tensors must have identical dimensions.');

assert(ndims(SRC)==3 && size(SRC,1)==size(SRC,2), ...
    'ASCT:Spectral:InvalidShape', ...
    'Expected ROI x ROI x frequency tensors.');

for A = {SRC,LC,UNC}
    assert(isreal(A{1}) && all(isfinite(A{1}(:))), ...
        'ASCT:Spectral:InvalidValues', ...
        'Connectivity tensors must be real and finite.');
end

n = size(SRC,1);
roi = string(roi(:));

assert(numel(roi)==n);
assert(numel(unique(roi))==n);

M = struct();

M.rmseLC = sqrt(mean((LC-SRC).^2,3));
M.rmseUNC = sqrt(mean((UNC-SRC).^2,3));

M.maeLC = mean(abs(LC-SRC),3);
M.maeUNC = mean(abs(UNC-SRC),3);

M.cosineLC = localCosine(LC,SRC);
M.cosineUNC = localCosine(UNC,SRC);

M.gain = M.rmseUNC-M.rmseLC;

M.mask = ~eye(n);

[row,col] = find(M.mask);

T = table( ...
    row,col,roi(row),roi(col), ...
    M.rmseLC(M.mask), ...
    M.rmseUNC(M.mask), ...
    M.maeLC(M.mask), ...
    M.maeUNC(M.mask), ...
    M.cosineLC(M.mask), ...
    M.cosineUNC(M.mask), ...
    M.gain(M.mask), ...
    'VariableNames',{'RowIndex','ColumnIndex','RowROI','ColumnROI', ...
    'RMSE_LC_SRC','RMSE_UNC_SRC', ...
    'MAE_LC_SRC','MAE_UNC_SRC', ...
    'Cosine_LC_SRC','Cosine_UNC_SRC','LC_Gain'});

M.meanRMSELC = mean(M.rmseLC(M.mask));
M.meanRMSEUNC = mean(M.rmseUNC(M.mask));

M.edgesImproved = nnz(M.gain(M.mask)>0);
M.edgesWorsened = nnz(M.gain(M.mask)<0);
M.edgesUnchanged = nnz(M.gain(M.mask)==0);

M.relativeImprovement = NaN;

if M.meanRMSEUNC>0
    M.relativeImprovement = ...
        1-M.meanRMSELC/M.meanRMSEUNC;
end

end

function C = localCosine(A,B)

denom = sqrt(sum(A.^2,3)).*sqrt(sum(B.^2,3));

C = nan(size(denom));

valid = denom>0;

num = sum(A.*B,3);

C(valid) = num(valid)./denom(valid);

C(valid) = max(-1,min(1,C(valid)));

end
