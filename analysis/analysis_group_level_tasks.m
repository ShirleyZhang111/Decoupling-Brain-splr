% Group-level analysis of task-state coupling component (S+rank-1)
% 7 tasks
results_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');
load(fullfile(results_dir, 'group_emotion_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_gambling_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_language_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_motor_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_relational_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_social_Coup_rank1.mat'))
load(fullfile(results_dir, 'group_wm_Coup_rank1.mat'))

%% Analysis of Generative rank-1 component U
% Rest vs task on the rank-1 factor u. Rest is 379 x 1 x 395. Each task
% file is 379 x 1 x 400; columns 1:395 are the shared subjects, same order.
% Flip a vector when most entries are negative, then keep the signed u.
% Each repeat draws a subject-wise 316/79 split. One person contributes
% the resting vector and one task vector drawn from that person's seven
% tasks, and both stay on the same side. One linear SVM, 1000 repeats.
if ~exist('results_dir', 'var')
    results_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');
end
load(fullfile(results_dir, 'group_rest_Coup_rank1.mat'), 'U_rest');
load(fullfile(results_dir, 'group_wm_Coup_rank1.mat'), 'U_wm');
load(fullfile(results_dir, 'group_relational_Coup_rank1.mat'), 'U_relational');
load(fullfile(results_dir, 'group_language_Coup_rank1.mat'), 'U_language');
load(fullfile(results_dir, 'group_motor_Coup_rank1.mat'), 'U_motor');
load(fullfile(results_dir, 'group_social_Coup_rank1.mat'), 'U_social');
load(fullfile(results_dir, 'group_emotion_Coup_rank1.mat'), 'U_emotion');
load(fullfile(results_dir, 'group_gambling_Coup_rank1.mat'), 'U_gambling');

U_rest = align_positive_majority(squeeze(U_rest));
task_U = {squeeze(U_wm), squeeze(U_relational), squeeze(U_language), ...
    squeeze(U_motor), squeeze(U_social), squeeze(U_emotion), squeeze(U_gambling)};
n_shared = size(U_rest, 2);
for t = 1:numel(task_U)
    if size(task_U{t}, 1) ~= size(U_rest, 1) || size(task_U{t}, 2) < n_shared
        error('Task %d u is %s; rest u is %s.', t, ...
            mat2str(size(task_U{t})), mat2str(size(U_rest)));
    end
    task_U{t} = align_positive_majority(task_U{t}(:, 1:n_shared));
end

n_repeats_u = 1000;
n_permutations_u = 1000;
rng('shuffle');
[acc_rest_task, C_rest_task, split_u] = ...
    classify_rest_vs_task(U_rest, task_U, n_repeats_u);
fprintf('Rest vs task accuracy: %.3f +/- %.3f\n', mean(acc_rest_task), std(acc_rest_task));
plot_confusion(C_rest_task, {'Rest','Task'}, 'Rest vs task test confusion (one subject split)');

% t-SNE uses the training vectors only. Colors are assigned afterwards.
Y_tsne_u = tsne(split_u.X_train, 'NumDimensions', 2, ...
    'Perplexity', 50, 'Standardize', false);
figure;
hold on;
rest_rows = split_u.Y_train == 1;
task_rows = split_u.Y_train == 2;
scatter(Y_tsne_u(rest_rows, 1), Y_tsne_u(rest_rows, 2), 20, 'filled', ...
    'MarkerFaceColor', [0.75 0.15 0.15]);
scatter(Y_tsne_u(task_rows, 1), Y_tsne_u(task_rows, 2), 20, 'filled', ...
    'MarkerFaceColor', [0.20 0.40 0.75]);
axis square;
xlabel('t-SNE 1');
ylabel('t-SNE 2');
legend({'Rest','Task'}, 'Location', 'best');
title('Training-set rank-1 factors');

[perm_acc_rest_task, p_rest_task] = permute_labels_binary_svm(split_u, n_permutations_u);
figure;
histogram(perm_acc_rest_task, 30, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'none');
hold on;
xline(split_u.accuracy, 'r', 'LineWidth', 2);
xlabel('Classification accuracy');
ylabel('Count');
title(sprintf('Rest vs task label permutation (p = %.4f)', p_rest_task));
legend({'Shuffled labels', 'Same-split accuracy'}, 'Location', 'best');

%% Analysis of Generative sparse component S (7 tasks)
% Data: results/group_*_Coup_rank1.mat, Sparse_Coup_* is 379 x 379 x 400.
% Order is WM, relational, language, motor, social, emotion, gambling.
% Drop the diagonal, then stack the 400 subjects by a subject-wise 320/80
% split (2240 training columns, 560 test columns). The same person stays
% entirely in train or entirely in test. PCA keeps d = 400 components fit
% on the training columns only; the test columns use that mean and those
% loadings. Each of the 1000 repeats redraws the subjects and refits PCA.
if ~exist('results_dir', 'var')
    results_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');
end
load(fullfile(results_dir, 'group_wm_Coup_rank1.mat'), 'Sparse_Coup_wm');
load(fullfile(results_dir, 'group_relational_Coup_rank1.mat'), 'Sparse_Coup_relational');
load(fullfile(results_dir, 'group_language_Coup_rank1.mat'), 'Sparse_Coup_language');
load(fullfile(results_dir, 'group_motor_Coup_rank1.mat'), 'Sparse_Coup_motor');
load(fullfile(results_dir, 'group_social_Coup_rank1.mat'), 'Sparse_Coup_social');
load(fullfile(results_dir, 'group_emotion_Coup_rank1.mat'), 'Sparse_Coup_emotion');
load(fullfile(results_dir, 'group_gambling_Coup_rank1.mat'), 'Sparse_Coup_gambling');

d_pca = 400;
n_repeats = 1000;
n_permutations = 1000;
task_names = {'WM','Relational','Language','Motor','Social','Emotion','Gambling'};
task_S = {Sparse_Coup_wm, Sparse_Coup_relational, Sparse_Coup_language, ...
    Sparse_Coup_motor, Sparse_Coup_social, Sparse_Coup_emotion, Sparse_Coup_gambling};
expected_size = [379, 379, 400];
for t = 1:numel(task_S)
    if ~isequal(size(task_S{t}), expected_size)
        error('Sparse_Coup for task %d is %s, expected 379 x 379 x 400.', ...
            t, mat2str(size(task_S{t})));
    end
end

rng('shuffle');
[acc_7tasks, C_7tasks, split_7tasks] = ...
    classify_sparse_subjectwise(task_S, d_pca, n_repeats);
fprintf('7-task accuracy: %.3f +/- %.3f\n', mean(acc_7tasks), std(acc_7tasks));
plot_confusion(C_7tasks, task_names, '7-task test confusion (one subject split)');

% t-SNE is fit on the training PCA scores only. Do not rescale components:
% their variances are the PCA eigenvalues. Colors are assigned afterwards.
Y_tsne_S = tsne(split_7tasks.X_train, 'NumDimensions', 2, ...
    'Perplexity', 30, 'Standardize', false);
figure;
hold on;
colors_7 = lines(numel(task_names));
for t = 1:numel(task_names)
    idx_t = split_7tasks.Y_train == t;
    scatter(Y_tsne_S(idx_t, 1), Y_tsne_S(idx_t, 2), 12, colors_7(t, :), 'filled');
end
axis square;
xlabel('t-SNE 1');
ylabel('t-SNE 2');
legend(task_names, 'Location', 'bestoutside');
title('Training-set PCA features');

% Label permutation keeps this split and its PCA features fixed.
[perm_acc_7tasks, p_7tasks] = permute_labels_svm(split_7tasks, n_permutations);
figure;
histogram(perm_acc_7tasks, 30, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'none');
hold on;
xline(split_7tasks.accuracy, 'r', 'LineWidth', 2);
xlabel('Classification accuracy');
ylabel('Count');
title(sprintf('7-task label permutation (p = %.4f)', p_7tasks));
legend({'Shuffled labels', 'Same-split accuracy'}, 'Location', 'best');

%% Analysis of Generative sparse component S (sub-tasks)
% Each pair is stacked and reduced inside its own subject split.
% 0-back / 2-back is shown here. Language (story vs. math) and social
% (random motion vs. mental inference) use the same call on their own
% matrices, including a separate training mean and loading matrix.
if ~exist('results_dir', 'var')
    results_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');
end
subtask_file = fullfile(results_dir, 'group_wm_subtasks_Coup_rank1.mat');
if ~isfile(subtask_file)
    fprintf('Sub-task file not found, skipped: %s\n', subtask_file);
else
    load(subtask_file);

    [acc_wm_subtasks, C_wm, split_wm] = ...
        classify_sparse_subjectwise({Sparse_Coup_0bk, Sparse_Coup_2bk}, d_pca, n_repeats);
    fprintf('WM sub-task accuracy: %.3f +/- %.3f\n', mean(acc_wm_subtasks), std(acc_wm_subtasks));
    plot_confusion(C_wm, {'0-back','2-back'}, 'WM sub-task test confusion (one subject split)');

    [perm_accuracies, p_value] = permute_labels_svm(split_wm, n_permutations);
    true_accuracy = split_wm.accuracy;
    figure;
    histogram(perm_accuracies, 30, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'none');
    hold on;
    xline(true_accuracy, 'r', 'LineWidth', 2);
    xlabel('Classification accuracy');
    ylabel('Count');
    title(sprintf('WM sub-task label permutation (p = %.4f)', p_value));
    legend({'Shuffled labels', 'Same-split accuracy'}, 'Location', 'best');
end

function U = align_positive_majority(U)
%ALIGN_POSITIVE_MAJORITY  Flip columns whose entries are mostly negative.
    neg = sum(U < 0, 1);
    pos = sum(U > 0, 1);
    U(:, neg > pos) = -U(:, neg > pos);
    U(isnan(U)) = 0;
end

function [acc, C_last, split_last] = classify_rest_vs_task(U_rest, task_U, n_repeats)
%CLASSIFY_REST_VS_TASK  Subject hold-out of resting and one random task u.
    [N, n_sub] = size(U_rest);
    L = numel(task_U);
    n1 = floor(n_sub * 4 / 5);
    n2 = n_sub - n1;
    fprintf(['Rest vs task: %d regions, %d subjects, %d tasks\n', ...
        'Subject split: train %d, test %d\n'], N, n_sub, L, n1, n2);

    acc = zeros(n_repeats, 1);
    C_last = [];
    split_last = struct();
    for rep = 1:n_repeats
        subj_perm = randperm(n_sub);
        train_subj = subj_perm(1:n1);
        test_subj = subj_perm(n1+1:end);
        task_pick = randi(L, 1, n_sub);
        U_task = zeros(N, n_sub);
        for t = 1:L
            use = task_pick == t;
            U_task(:, use) = task_U{t}(:, use);
        end

        X_train = [U_rest(:, train_subj), U_task(:, train_subj)]';
        Y_train = [ones(n1, 1); 2 * ones(n1, 1)];
        X_test = [U_rest(:, test_subj), U_task(:, test_subj)]';
        Y_test = [ones(n2, 1); 2 * ones(n2, 1)];

        svm_model = fitcsvm(X_train, Y_train, ...
            'KernelFunction', 'linear', ...
            'Standardize', false, ...
            'ClassNames', [1; 2]);
        Y_pred = predict(svm_model, X_test);
        C_last = confusionmat(Y_test, Y_pred, 'Order', [1; 2]);
        acc(rep) = sum(diag(C_last)) / sum(C_last(:));

        split_last.X_train = X_train;
        split_last.Y_train = Y_train;
        split_last.X_test = X_test;
        split_last.Y_test = Y_test;
        split_last.accuracy = acc(rep);
        split_last.train_subj = train_subj;
        split_last.test_subj = test_subj;
        split_last.task_pick = task_pick;

        if mod(rep, 100) == 0
            fprintf('subject split %d/%d, accuracy %.3f\n', rep, n_repeats, acc(rep));
        end
    end
end

function [perm_acc, p_value] = permute_labels_binary_svm(split, n_perm)
%PERMUTE_LABELS_BINARY_SVM  Shuffle rest/task labels on a fixed subject split.
    Y_all = [split.Y_train; split.Y_test];
    n_all = numel(Y_all);
    n_train = numel(split.Y_train);
    perm_acc = zeros(n_perm, 1);
    for perm = 1:n_perm
        Ytr = [];
        Yte = [];
        for trial = 1:100
            Y_shuf = Y_all(randperm(n_all));
            Ytr = Y_shuf(1:n_train);
            Yte = Y_shuf(n_train+1:end);
            if numel(unique(Ytr)) == 2
                break;
            end
        end
        if numel(unique(Ytr)) < 2
            error('Label permutation left a class out of the training split.');
        end
        svm_model = fitcsvm(split.X_train, Ytr, ...
            'KernelFunction', 'linear', ...
            'Standardize', false, ...
            'ClassNames', [1; 2]);
        Y_pred = predict(svm_model, split.X_test);
        perm_acc(perm) = sum(Y_pred == Yte) / numel(Yte);
        if mod(perm, 100) == 0
            fprintf('permutation %d/%d\n', perm, n_perm);
        end
    end
    p_value = (sum(perm_acc >= split.accuracy) + 1) / (n_perm + 1);
end

function [acc, C_last, split_last] = classify_sparse_subjectwise(S_list, d_pca, n_repeats)
%CLASSIFY_SPARSE_SUBJECTWISE  Subject hold-out, then train-only PCA, then SVM.
%   S_list{t} is N x N x subjects. Subject index is aligned across tasks.
%   Samples are stored as rows after PCA, which is the transpose of the
%   column-stacked feature matrix in the write-up.

    L = numel(S_list);
    [N, N2, n_sub] = size(S_list{1});
    if N ~= N2
        error('Sparse coupling matrix must be square.');
    end
    feat = cell(L, 1);
    for t = 1:L
        if ~isequal(size(S_list{t}), [N, N, n_sub])
            error('Task %d does not match N x N x subjects.', t);
        end
        feat{t} = vectorize_offdiag(S_list{t});
    end

    n1 = floor(n_sub * 4 / 5);
    n2 = n_sub - n1;
    if n1 < 2 || n2 < 1
        error('Need at least two training subjects and one test subject.');
    end
    p = size(feat{1}, 1);
    fprintf(['Sparse features: %d off-diagonal connections, %d subjects, %d conditions\n', ...
        'Subject split: train %d, test %d; PCA components requested: %d\n'], ...
        p, n_sub, L, n1, n2, d_pca);

    acc = zeros(n_repeats, 1);
    C_last = [];
    split_last = struct();
    for rep = 1:n_repeats
        subj_perm = randperm(n_sub);
        train_subj = subj_perm(1:n1);
        test_subj = subj_perm(n1+1:end);

        [S_train, Y_train] = stack_task_blocks(feat, train_subj);
        [S_test, Y_test] = stack_task_blocks(feat, test_subj);

        % S_train is features x samples. pca sees samples x features, so mu
        % is the training column mean and coeff holds the first d loadings.
        d_use = min([d_pca, size(S_train, 2) - 1, size(S_train, 1)]);
        [coeff, score_train, ~, ~, ~, mu] = pca(S_train', ...
            'Algorithm', 'svd', 'Economy', true, 'NumComponents', d_use);
        score_test = bsxfun(@minus, S_test', mu) * coeff;
        score_train(isnan(score_train)) = 0;
        score_test(isnan(score_test)) = 0;

        svm_model = train_task_svm(score_train, Y_train, (1:L)');
        Y_pred = predict(svm_model, score_test);
        C_last = confusionmat(Y_test, Y_pred, 'Order', (1:L)');
        acc(rep) = sum(diag(C_last)) / sum(C_last(:));

        split_last.X_train = score_train;
        split_last.Y_train = Y_train;
        split_last.X_test = score_test;
        split_last.Y_test = Y_test;
        split_last.accuracy = acc(rep);
        split_last.train_subj = train_subj;
        split_last.test_subj = test_subj;

        if mod(rep, 100) == 0
            fprintf('subject split %d/%d, accuracy %.3f\n', rep, n_repeats, acc(rep));
        end
    end
end

function X = vectorize_offdiag(S)
%VECTORIZE_OFFDIAG  Drop the diagonal and stack the remaining entries.
    [N, ~, n_sub] = size(S);
    mask = ~eye(N);
    S = reshape(S, N * N, n_sub);
    X = S(mask(:), :);
    X(isnan(X)) = 0;
end

function [S_block, Y] = stack_task_blocks(feat, subj_idx)
%STACK_TASK_BLOCKS  Concatenate conditions; column i of every block is one subject.
    L = numel(feat);
    n = numel(subj_idx);
    p = size(feat{1}, 1);
    S_block = zeros(p, L * n);
    for t = 1:L
        cols = (t - 1) * n + (1:n);
        S_block(:, cols) = feat{t}(:, subj_idx);
    end
    Y = kron((1:L)', ones(n, 1));
end

function model = train_task_svm(X, Y, class_names)
%TRAIN_TASK_SVM  One-vs-rest linear SVM. Scores keep the PCA scaling.
    model = fitcecoc(X, Y, ...
        'Learners', templateSVM('KernelFunction', 'linear', 'Standardize', false), ...
        'Coding', 'onevsall', ...
        'ClassNames', class_names, ...
        'Verbose', 0);
end

function [perm_acc, p_value] = permute_labels_svm(split, n_perm)
%PERMUTE_LABELS_SVM  Shuffle condition labels; features and the split stay fixed.
    Y_all = [split.Y_train; split.Y_test];
    n_all = numel(Y_all);
    n_train = size(split.X_train, 1);
    n_class = numel(unique(Y_all));
    perm_acc = zeros(n_perm, 1);

    for perm = 1:n_perm
        Ytr = [];
        Yte = [];
        for trial = 1:100
            Y_shuf = Y_all(randperm(n_all));
            Ytr = Y_shuf(1:n_train);
            Yte = Y_shuf(n_train+1:end);
            if numel(unique(Ytr)) == n_class
                break;
            end
        end
        if numel(unique(Ytr)) < n_class
            error('Label permutation left a class out of the training split.');
        end

        svm_model = train_task_svm(split.X_train, Ytr, unique(Y_all));
        Y_pred = predict(svm_model, split.X_test);
        perm_acc(perm) = sum(Y_pred == Yte) / numel(Yte);
        if mod(perm, 100) == 0
            fprintf('permutation %d/%d\n', perm, n_perm);
        end
    end

    p_value = (sum(perm_acc >= split.accuracy) + 1) / (n_perm + 1);
end

function plot_confusion(C, class_names, title_str)
    K = size(C, 1);
    row_sum = sum(C, 2);
    prop = zeros(size(C));
    nonzero = row_sum > 0;
    prop(nonzero, :) = bsxfun(@rdivide, C(nonzero, :), row_sum(nonzero));

    figure;
    imagesc(prop, [0, 1]);
    axis square;
    colormap(parula);
    colorbar;
    xticks(1:K);
    yticks(1:K);
    xticklabels(class_names);
    yticklabels(class_names);
    xlabel('Predicted');
    ylabel('True');
    title(title_str);
    for i = 1:K
        for j = 1:K
            text(j, i, sprintf('%d\n%.1f%%', C(i, j), 100 * prop(i, j)), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
                'FontSize', 8);
        end
    end
end
