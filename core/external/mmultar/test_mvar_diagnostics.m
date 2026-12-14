function test_mvar_diagnostics
% TEST_MVAR_DIAGNOSTICS  Self-test of the MVAR goodness-of-fit diagnostics
% added to the MMULTAR package (whiteness of residuals, model stability).
%
% Simulates a known stable 3-channel MVAR(3) process
%     x1(t) = 0.95*sqrt(2)*x1(t-1) - 0.9025*x1(t-2) + e1(t)
%     x2(t) = 0.5*x1(t-2) + e2(t)
%     x3(t) = -0.4*x1(t-3) + e3(t)
% and checks that
%   1. the true coefficients are recognized as stable,
%   2. an artificially unstable set is recognized as unstable,
%   3. residuals of the correctly fitted model (p=3) pass the whiteness test,
%   4. residuals of an underfitted model (p=1) fail it,
%   5. the residual covariance from MVAR_RESIDUALS agrees with the one
%      returned by the estimator,
%   6. MVAR_CHI2SF reproduces known chi-square tail probabilities.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

fprintf('\n===== test_mvar_diagnostics =====\n');
rand('state',7); randn('state',7);

chans=3; p_true=3; npts=8000;
A=zeros(chans,chans,p_true);
A(1,1,1)= 0.95*sqrt(2);
A(1,1,2)=-0.9025;
A(2,1,2)= 0.5;
A(3,1,3)=-0.4;

% --- 1. stability of the true system -------------------------------------
st=mvar_stability(A);
fprintf('1. true system   : max|eig| = %.4f, stable = %d\n',st.max_modulus,st.stable);
assert(st.stable==1,'true system should be stable');
assert(abs(st.max_modulus-0.95)<1e-6,'max modulus of this system must be 0.95');

% --- 2. an unstable system ------------------------------------------------
Au=A; Au(1,1,2)=-1.21;   % product of the two roots becomes 1.21 -> |z|=1.1
stu=mvar_stability(Au);
fprintf('2. perturbed sys.: max|eig| = %.4f, stable = %d\n',stu.max_modulus,stu.stable);
assert(stu.stable==0,'perturbed system should be detected as unstable');
assert(stu.n_outside>=1,'at least one eigenvalue should be outside the unit circle');

% --- simulate -------------------------------------------------------------
burn=1000;
x=zeros(chans,npts+burn);
e=randn(chans,npts+burn);
for t=p_true+1:npts+burn
    v=e(:,t);
    for k=1:p_true
        v=v+A(:,:,k)*x(:,t-k);
    end
    x(:,t)=v;
end
dat=x(:,burn+1:end);
dat=dat-mean(dat,2)*ones(1,npts);

mv.norm0=1; mv.norm1=0; mv.norm2=0; mv.chans=chans; mv.recl=npts;

% --- 3. correct order -----------------------------------------------------
[d3,A3,V3]=mvar_diag_fit(dat,p_true,1,mv,1,'correct order p=3');
assert(d3.stability.stable==1,'fitted model at p=3 should be stable');
assert(d3.whiteness.p_LiMcLeod>0.01,...
    sprintf('whiteness should not be rejected at p=3 (p=%.4g)',d3.whiteness.p_LiMcLeod));
fprintf('3. p=3 fit       : max|eig|=%.4f, Li-McLeod p=%.4g, acf out %.1f%%  OK\n',...
    d3.stability.max_modulus,d3.whiteness.p_LiMcLeod,100*d3.whiteness.frac_out);

% coefficients recovered?
err=max(max(max(abs(A3-A))));
fprintf('   max |A_fitted - A_true| = %.4f\n',err);
assert(err<0.1,'coefficients should be recovered within 0.1');

% --- 4. underfitted model -------------------------------------------------
d1=mvar_diag_fit(dat,1,1,mv,0,'underfitted p=1');
fprintf('4. p=1 fit       : Li-McLeod p=%.3g, acf out %.1f%%\n',...
    d1.whiteness.p_LiMcLeod,100*d1.whiteness.frac_out);
assert(d1.whiteness.white==0,'underfitted model must fail the whiteness test');

% --- 5. residual covariance agreement -------------------------------------
[res,Vres,N]=mvar_residuals(dat,A3);
rel=max(max(abs(Vres-V3)))/max(max(abs(V3)));
fprintf('5. residual cov. : N=%d, max rel. difference to estimator V = %.3g\n',N,rel);
assert(rel<0.05,'residual covariance should agree with the estimator output');

% --- 6. chi-square tail ---------------------------------------------------
pv=mvar_chi2sf([3.84146 5.99146 0],1);
fprintf('6. chi2sf        : P(X>3.84|df=1)=%.4f (0.0500), P(X>0)=%.4f (1.0000)\n',pv(1),pv(3));
assert(abs(pv(1)-0.05)<1e-4,'chi2 tail at 3.84146 with 1 df must be 0.05');
assert(abs(mvar_chi2sf(5.99146,2)-0.05)<1e-4,'chi2 tail at 5.99146 with 2 df must be 0.05');

% --- 7. short window: the test must be skipped, not raise an error --------
% A window of 2*p+1 points or less leaves too few residuals for a portmanteau
% statistic; MVAR_WHITENESS must then return valid=0 with NaN statistics so
% that the surrounding computation (spectra, DTF, PDC) survives.
pS=3;
dshort=mvar_diagnostics(dat(:,1:2*pS+1),A3(:,:,1:pS),[],0.05,0,'');
assert(dshort.whiteness.valid==0,'whiteness must be flagged as not assessed for a 2*p+1 window');
assert(isnan(dshort.whiteness.white),'whiteness.white must be NaN, not 0 or 1, when not assessed');
assert(isnan(dshort.whiteness.p_LiMcLeod),'p_LiMcLeod must be NaN when not assessed');
assert(~isnan(dshort.whiteness.max_abs_inst),'lag-0 quantities must still be filled');
assert(strcmp(dshort.ok_basis,'stability only (whiteness not assessed)'),...
    'ok_basis must record that whiteness was not assessed');
dlong=mvar_diagnostics(dat(:,1:2*pS+2),A3(:,:,1:pS),[],0.05,0,'');
assert(dlong.whiteness.valid==1,'2*p+2 points must be enough to form the test');
fprintf('7. short window  : %d pts -> not assessed, %d pts -> assessed (p=%d)\n',...
    2*pS+1,2*pS+2,pS);
assert(numel(fieldnames(dshort.whiteness))==numel(fieldnames(dlong.whiteness)),...
    'both branches must return the same fields');

% --- 8. report for a set of fits (short-time mode) ------------------------
dd=[d3 d1];
mvar_diag_report(dd,'(two test fits)');
mvar_diag_report([dshort dlong],'(short / long window)');

fprintf('===== all tests passed =====\n\n');
