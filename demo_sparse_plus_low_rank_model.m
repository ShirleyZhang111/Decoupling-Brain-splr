% Sparse-plus-low-rank model
% This code implements the sparse-plus-low-rank model for fMRI data analysis

% Load rs-fMRI signals (available datasets: HCP, HCPex, HCP-voxel, UKB)
data_path = './data/';
file_name = 'HCPex_rest_data.mat';
save_path = './results/';

% Set configuration parameters for nonlinear model
cfg.rank = 1; % rank of low-rank component rank = 0,1,2,3,...
cfg.maxit = 2000;
cfg.tol = 1e-8;

% coupling mechanism:
% bipartite: Bipartite conjugate coupling mechanism 
% amplitude: Amplitude-based coupling mechanism
cfg.mechanism = 'bipartite'; 

cfg.T = 101:600; 
cfg.mu = 0.1*length(cfg.T);
cfg.xi = 100;
cfg.data_path = data_path;
cfg.file_name = file_name;
cfg.save_path = save_path;

% Estimate Model Parameters from rs-fMRI data using nonlinear model
[coeff, sparse, u, v, v_hat, res,~,~] = generate_coupling_components(cfg);

R2_GSR2 = calc_GSR_R2(cfg);

% Check the convergence
figure;
n_iter = find(res(1,:) > 0, 1, 'last');
semilogy(res(:, 1:n_iter)')
legend({ ...%%
    '$\|Y-S\|_F/N$', ...
    '$\|S-S_0\|_F/N$', ...
    '$\|\theta-\theta_0\|_2/\sqrt{m}$', ...
    '$\max(\|U-U_0\|_F,\|V-V_0\|_F)/\sqrt{Nk}$'}, ...
    'Interpreter', 'latex', 'Location', 'best')

% Nonzeros pattren of sparse coupling matrix
figure; spy(sparse);

% Calculate the correlation between u-factor and gradient (individual, cerebral cortex)
load('data\HCP360_gradient.mat')
if sum(u < 0) > sum(u > 0)
    u = -u;
    v = -v;
end
[r1,p1] = corr(u(1:360),gradient_HCP360);

% Calculate the correlation between u-factor and GSR_R2 (individual)
[r2,p2] = corr(u,R2_GSR2);

if sum(real(v_hat) < 0) > sum(real(v_hat) > 0)
    v_hat = -v_hat;
end
[r3,p3] = corr(real(v_hat),R2_GSR2);
[r4,p4] = corr(real(v_hat),u);
