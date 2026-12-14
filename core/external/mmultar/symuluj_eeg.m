function out=symuluj_eeg(spec)
% SYMULUJ_EEG  Simulated EEG-like data with a known connectivity structure.
%
%   out=symuluj_eeg(spec)
%
%   Builds a multivariate AR process whose diagonal carries the rhythms and
%   whose off-diagonal entries carry the couplings, writes it as a float32
%   data file, writes a matching MMULTAR command file, and returns the true
%   coefficients so that an estimate can be compared with them.
%
%   SPEC is a structure; every field has a default:
%
%     fs        sampling frequency [Hz]                        (128)
%     npts      points per trial                               (1024)
%     trials    number of trials                               (1)
%     reso      cell array, one entry per channel, each a matrix with one
%               row [f0 bandwidth] per rhythm of that channel, in Hz; an
%               empty entry makes the channel white
%               (default: three channels, 10 Hz / 10 Hz / 20 Hz)
%     conn      couplings, one row per connection:
%                 [from to lag strength]
%               LAG in samples, so the delay is lag/fs seconds; STRENGTH is
%               the coefficient A(to,from,lag) of the model
%                                        (default: 1->2 lag 3, 2->3 lag 5)
%     noisestd  innovation standard deviation per channel       (ones)
%     mix       instantaneous mixing matrix, chans x chans, applied to the
%               generated sources: the volume conduction of real EEG.  []
%               leaves the sources alone.  A scalar a builds a matrix with 1
%               on the diagonal and a on every off-diagonal entry.      ([])
%     snr       signal to noise ratio in dB of white measurement noise added
%               after generation; [] adds none                          ([])
%     ma        moving average part: a scalar s stands for s*I at lag 1, or
%               give a chans x chans x q array.  The innovation becomes
%               e(t) + sum_j MA_j e(t-j), so the process is a VARMA and no
%               finite AR represents it exactly                          ([])
%     tv         coefficients varying in time: the couplings are scaled
%               linearly from 1 at the first sample to TV at the last, the
%               rhythms left alone.  tv=0 fades a coupling out, tv=2 doubles
%               it.  Stability is checked at both ends                   ([])
%     decimate  generate at decimate*fs and keep every decimate-th sample.
%               The rhythms are designed at the high rate, so both f0 and the
%               bandwidth keep their meaning in Hz for the written signal -
%               subsampling raises every pole to the power DECIMATE, which
%               leaves the underlying continuous time pole alone - but it
%               turns the AR process into an ARMA one.  A is then the model
%               of the fast process: it has DECIMATE times as many lags per
%               second as the written data and must not be compared with a
%               fit to it.  Judge that variant by the spectra and by DTF,
%               not by the coefficients                                  ([])
%     burn      samples generated and discarded before the record     (1000)
%     seed      seed of both generators; [] leaves them alone            (1)
%     fname     name of the data file                     ('symeeg.dat')
%     cmdfile   name of the command file; '' writes none  ('symeeg.cmd')
%     descfil   channel description file written into the command file ('')
%     pord      model order written into the command file (0 = the true one)
%     savetruth 1 writes <fname>_truth.mat with A, V and SPEC            (1)
%
%   OUT has the fields:
%     A, V       the true coefficients, chans x chans x p, and the
%                innovation covariance
%     dat        the data, chans x npts x trials
%     p, chans, fs
%     stability  output of MVAR_STABILITY for the true model
%     fname, cmdfile, truthfile
%     truth_exact  1 when the written data really is the MVAR process given
%                  by A and V.  Five options break that, each in its own way:
%                  MIX (mixed sources are an MVAR with an instantaneous
%                  term), SNR (additive noise is not an MVAR process at
%                  all), MA (a VARMA has no finite AR form), TV (no single
%                  set of coefficients holds over the record) and DECIMATE
%                  (a subsampled AR process is ARMA).  A still says what was
%                  put in, but an estimate cannot be expected to return it.
%                  Those are the variants worth quoting accuracy from: a run
%                  that generates and fits the same model class measures the
%                  implementation, not the method.
%     A_end        with TV, the coefficients at the last sample
%
%   The process is checked for stability before anything is written; an
%   unstable set of coefficients is an error, not a warning.
%
%   Example - the default system, one long record:
%
%       out=symuluj_eeg(struct('npts',8000));
%       [A,V]=mvar_estimate(out.dat,out.p,1,struct('norm0',1,'norm1',0,'norm2',0));
%       max(max(max(abs(A-out.A))))      % how well the fit returns the truth
%
%   See also MVAR_ESTIMATE, MVAR_STABILITY, MMCMD, MULT_AR_CALC.
%
% part of the MMULTAR package (GPLv3 http://www.gnu.org/licenses/gpl-3.0.txt)

if nargin<1, spec=struct(); end

spec=defaults(spec);
chans=numel(spec.reso);

dec=spec.decimate;
if isempty(dec), dec=1; end
if dec~=round(dec) || dec<1
    error('symuluj_eeg:badDecimate','spec.decimate must be a positive integer');
end

% --- coefficients ------------------------------------------------------
% With decimation the process is generated at dec*fs; the rhythms are
% designed at that rate so that f0 keeps meaning the frequency of the
% written signal.
hispec=spec;
hispec.fs=spec.fs*dec;
[A,p]=build_A(hispec,chans);
st=mvar_stability(A);
if ~st.stable
    error('symuluj_eeg:unstable',...
        ['the coefficients give an unstable process (max|eig|=%.4f): ' ...
         'lower the coupling strengths or widen the rhythms'],st.max_modulus);
end

% Time varying couplings: the end point must be stable too, otherwise the
% process blows up somewhere in the middle of the record.
A_end=A;
if ~isempty(spec.tv)
    if numel(spec.tv)~=1 || ~isnumeric(spec.tv)
        error('symuluj_eeg:badTv','spec.tv must be a single number');
    end
    for i=1:size(spec.conn,1)
        fr=spec.conn(i,1); to=spec.conn(i,2); lag=spec.conn(i,3);
        A_end(to,fr,lag)=A(to,fr,lag)*spec.tv;
    end
    st2=mvar_stability(A_end);
    if ~st2.stable
        error('symuluj_eeg:unstableEnd',...
            'with tv=%g the coefficients at the end of the record are unstable (max|eig|=%.4f)',...
            spec.tv,st2.max_modulus);
    end
end

% Moving average part
MA=spec.ma;
if ~isempty(MA)
    if numel(MA)==1
        MA=MA*eye(chans);
    end
    if size(MA,1)~=chans || size(MA,2)~=chans
        error('symuluj_eeg:badMa','spec.ma must be a scalar or chans x chans x q');
    end
end

% --- generation --------------------------------------------------------
if ~isempty(spec.seed)
    % both generators: RANDN drives the innovations, RAND is what RANDPERM
    % and anything else would use
    randn('seed',spec.seed);
    rand('seed',spec.seed);
end
V=diag(spec.noisestd.^2);
dat=zeros(chans,spec.npts,spec.trials);
nkeep=spec.npts;
ngen=nkeep*dec;                 % samples of the fast process that are kept
q=0;
if ~isempty(MA), q=size(MA,3); end
for tr=1:spec.trials
    n=ngen+spec.burn;
    x=zeros(chans,n);
    e=diag(spec.noisestd)*randn(chans,n);
    u=e;
    for j=1:q                   % innovations filtered by the MA part
        u(:,j+1:end)=u(:,j+1:end)+MA(:,:,j)*e(:,1:end-j);
    end
    for t=max(p,q)+1:n
        v=u(:,t);
        if isempty(spec.tv)
            Ak=A;
        else
            % linear interpolation of the couplings over the kept record
            w=(t-spec.burn)/ngen;
            w=min(max(w,0),1);
            Ak=A+(A_end-A)*w;
        end
        for k=1:p
            v=v+Ak(:,:,k)*x(:,t-k);
        end
        x(:,t)=v;
    end
    y=x(:,spec.burn+1:end);
    dat(:,:,tr)=y(:,dec:dec:end);   % plain subsampling
end

% --- instantaneous mixing and measurement noise ------------------------
truth_exact=double(isempty(spec.ma) && isempty(spec.tv) && dec==1);
M=spec.mix;
if ~isempty(M)
    if numel(M)==1
        M=eye(chans)+M*(ones(chans)-eye(chans));
    end
    if ~isequal(size(M),[chans chans])
        error('symuluj_eeg:badMix','mix must be a scalar or a %dx%d matrix',chans,chans);
    end
    for tr=1:spec.trials
        dat(:,:,tr)=M*dat(:,:,tr);
    end
    truth_exact=0;
end
if ~isempty(spec.snr)
    for c=1:chans
        s2=var(reshape(dat(c,:,:),1,[]));
        dat(c,:,:)=dat(c,:,:)+sqrt(s2/10^(spec.snr/10))*randn(size(dat(c,:,:)));
    end
    truth_exact=0;
end

% --- data file ---------------------------------------------------------
% Column major order writes all channels of one sample, then the next
% sample, which is what WCZYTAJ_DANE expects: it reads the whole file and
% reshapes it to chans x npts x trials.
fid=fopen(spec.fname,'wb');
if fid<=0
    error('symuluj_eeg:cannotOpen','cannot open "%s" for writing',spec.fname);
end
fwrite(fid,dat,'float32');
fclose(fid);

% --- command file ------------------------------------------------------
cmdfile=spec.cmdfile;
if ~isempty(cmdfile)
    mv=mmcmd('default');
    mv.fname=spec.fname;
    mv.descfil=spec.descfil;
    mv.chans=chans;
    mv.recl=spec.npts;
    mv.ntrls=spec.trials;
    mv.fsamp=spec.fs;
    mv.fstart=0;
    mv.fend=spec.fs/2;
    if spec.pord>0
        mv.pord=spec.pord;
    else
        mv.pord=p;
    end
    mv.format=1;                 % float32
    mv.trial_mode=double(spec.trials==1);
    mmcmd('write',cmdfile,mv);
end

% --- ground truth ------------------------------------------------------
truthfile='';
if spec.savetruth
    [f_p,f_n]=fileparts(spec.fname);
    truthfile=fullfile(f_p,[f_n '_truth.mat']);
    save(truthfile,'A','V','A_end','spec');
end

out.A=A;
out.V=V;
out.dat=dat;
out.p=p;
out.chans=chans;
out.fs=spec.fs;
out.stability=st;
out.A_end=A_end;
out.decimate=dec;
out.fname=spec.fname;
out.cmdfile=cmdfile;
out.truthfile=truthfile;
out.truth_exact=truth_exact;

fprintf('symuluj_eeg: %d channel(s) x %d point(s) x %d trial(s), order %d, max|eig|=%.4f\n',...
    chans,spec.npts,spec.trials,p,st.max_modulus);
fprintf('             data %s\n',spec.fname);
if ~isempty(cmdfile),   fprintf('             command file %s\n',cmdfile); end
if ~isempty(truthfile), fprintf('             true coefficients %s\n',truthfile); end
if ~truth_exact
    fprintf(['             NOTE: mixing and/or measurement noise were applied, so the\n' ...
             '             data is no longer the MVAR process given by A and V\n']);
end

%--------------------------------------------------------------------------
function spec=defaults(spec)
d=struct('fs',128,'npts',1024,'trials',1,...
    'conn',[1 2 3 0.45; 2 3 5 0.35],...
    'mix',[],'snr',[],'ma',[],'tv',[],'decimate',[],'burn',1000,'seed',1,...
    'fname','symeeg.dat','cmdfile','symeeg.cmd','descfil','',...
    'pord',0,'savetruth',1);
f=fieldnames(d);
for i=1:numel(f)
    if ~isfield(spec,f{i}) || (isempty(spec.(f{i})) && ~any(strcmp(f{i},{'mix','snr','ma','tv','decimate','descfil','cmdfile','seed'})))
        spec.(f{i})=d.(f{i});
    end
end
if ~isfield(spec,'reso')
    spec.reso={[10 2],[10 2],[20 5]};
end
if ~iscell(spec.reso)
    error('symuluj_eeg:badReso','spec.reso must be a cell array, one entry per channel');
end
if ~isfield(spec,'noisestd') || isempty(spec.noisestd)
    spec.noisestd=ones(1,numel(spec.reso));
end
spec.noisestd=spec.noisestd(:)';
if numel(spec.noisestd)~=numel(spec.reso)
    error('symuluj_eeg:badNoise','spec.noisestd needs one entry per channel');
end

%--------------------------------------------------------------------------
function [A,p]=build_A(spec,chans)
% Diagonal: one second order resonator per rhythm, multiplied together.
% A pole of radius r at angle 2*pi*f0/fs gives a peak at f0 whose half power
% width is about -log(r)*fs/pi, so r=exp(-pi*B/fs) sets the bandwidth.
poly=cell(1,chans);
pmax=0;
for c=1:chans
    R=spec.reso{c};
    q=1;
    for i=1:size(R,1)
        f0=R(i,1); B=R(i,2);
        if f0<=0 || f0>=spec.fs/2
            error('symuluj_eeg:badFreq','channel %d: f0=%g is not inside (0,fs/2)',c,f0);
        end
        if B<=0
            error('symuluj_eeg:badWidth','channel %d: bandwidth must be positive',c);
        end
        r=exp(-pi*B/spec.fs);
        a1=2*r*cos(2*pi*f0/spec.fs);
        a2=-r*r;
        q=conv(q,[1 -a1 -a2]);
    end
    poly{c}=q;
    pmax=max(pmax,numel(q)-1);
end
if ~isempty(spec.conn)
    if size(spec.conn,2)~=4
        error('symuluj_eeg:badConn','spec.conn needs four columns: [from to lag strength]');
    end
    pmax=max(pmax,max(spec.conn(:,3)));
end
p=max(pmax,1);

A=zeros(chans,chans,p);
for c=1:chans
    q=poly{c};
    for k=1:numel(q)-1
        A(c,c,k)=-q(k+1);
    end
end
for i=1:size(spec.conn,1)
    fr=spec.conn(i,1); to=spec.conn(i,2); lag=spec.conn(i,3); w=spec.conn(i,4);
    if fr<1 || fr>chans || to<1 || to>chans
        error('symuluj_eeg:badChannel','connection %d points outside 1..%d',i,chans);
    end
    if lag<1 || lag~=round(lag)
        error('symuluj_eeg:badLag','connection %d: lag must be a positive integer',i);
    end
    A(to,fr,lag)=A(to,fr,lag)+w;
end
