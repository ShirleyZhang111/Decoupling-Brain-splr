% Per subject, count how many of the top 50 length-7 cycles contain at least
% half of the regions in a predefined set. With these sets that minimum is two
% regions. The proportion is that count divided by 50.
% Language asymmetry is the left proportion minus the right proportion.
% Right-core asymmetry is the right proportion minus the left proportion.

base = fullfile(fileparts(mfilename('fullpath')), ...
    '..', 'submit', 'Plos_cb_Rebuttal', 'sections');
L = load(fullfile(base, 'individual_path_left_top50.mat'), 'path_left');
R = load(fullfile(base, 'individual_path_right_top50.mat'), 'path_right');

path_left = L.path_left;    % 50 x 9 x nSub; columns 1:7 are the cycle nodes
path_right = R.path_right;
nSub = size(path_left, 3);
nCyc = size(path_left, 1);
if size(path_right, 3) ~= nSub || size(path_right, 1) ~= nCyc
    error('Left and right cycle arrays do not match.');
end

lang_names = {'45', '47l', 'STSvp', 'STSva', 'PGi'};
core_names = {'p9-46v', 'IP1', 'IP2', 'TE1p'};
min_regions = 2;

n_lang_left = count_cycles(path_left, lang_names, 'L_', min_regions);
n_lang_right = count_cycles(path_right, lang_names, 'R_', min_regions);
n_core_left = count_cycles(path_left, core_names, 'L_', min_regions);
n_core_right = count_cycles(path_right, core_names, 'R_', min_regions);

frac_lang_left = n_lang_left / nCyc;
frac_lang_right = n_lang_right / nCyc;
frac_core_left = n_core_left / nCyc;
frac_core_right = n_core_right / nCyc;

asym_lang = frac_lang_left - frac_lang_right;
asym_core = frac_core_right - frac_core_left;

region_names = [lang_names, core_names];
n_each_left = zeros(nSub, numel(region_names));
n_each_right = zeros(nSub, numel(region_names));
for r = 1:numel(region_names)
    n_each_left(:, r) = count_region(path_left, region_names{r}, 'L_');
    n_each_right(:, r) = count_region(path_right, region_names{r}, 'R_');
end

summary = table( ...
    ["language"; "right_core"], ...
    [mean(n_lang_left); mean(n_core_left)], ...
    [std(n_lang_left); std(n_core_left)], ...
    [mean(n_lang_right); mean(n_core_right)], ...
    [std(n_lang_right); std(n_core_right)], ...
    'VariableNames', {'group', 'left_mean', 'left_sd', 'right_mean', 'right_sd'});

out_file = fullfile(base, 'individual_circuit_asymmetry.mat');
save(out_file, 'lang_names', 'core_names', 'region_names', 'min_regions', 'nCyc', ...
    'n_lang_left', 'n_lang_right', 'n_core_left', 'n_core_right', ...
    'frac_lang_left', 'frac_lang_right', 'frac_core_left', 'frac_core_right', ...
    'asym_lang', 'asym_core', 'n_each_left', 'n_each_right', 'summary', '-append');

subject = (1:nSub).';
per_subject = table(subject, n_lang_left, n_lang_right, n_core_left, n_core_right);
for r = 1:numel(region_names)
    tag = strrep(region_names{r}, '-', '_');
    per_subject.(['n_left_' tag]) = n_each_left(:, r);
    per_subject.(['n_right_' tag]) = n_each_right(:, r);
end
writetable(per_subject, fullfile(base, 'individual_cycle_counts.csv'));
writetable(summary, fullfile(base, 'individual_cycle_counts_summary.csv'));

fprintf('n = %d subjects, %d cycles each, criterion >= %d regions in one cycle\n', ...
    nSub, nCyc, min_regions);
report_percent('Language left', n_lang_left, nCyc);
report_percent('Language right', n_lang_right, nCyc);
report_percent('Core left', n_core_left, nCyc);
report_percent('Core right', n_core_right, nCyc);
p_lang = signrank(n_lang_left, n_lang_right);
p_core = signrank(n_core_left, n_core_right);
fprintf('Language signrank p = %.6e\n', p_lang);
fprintf('Core signrank p = %.6e\n', p_core);
fprintf('Language L>R %d, equal %d, R>L %d\n', ...
    nnz(n_lang_left > n_lang_right), nnz(n_lang_left == n_lang_right), nnz(n_lang_left < n_lang_right));
fprintf('Core L>R %d, equal %d, R>L %d\n', ...
    nnz(n_core_left > n_core_right), nnz(n_core_left == n_core_right), nnz(n_core_left < n_core_right));
fprintf('Saved %s\n', out_file);

function n_hit = count_cycles(path, names, prefix, k)
nCyc = size(path, 1);
nSub = size(path, 3);
targets = strcat(prefix, names);
n_hit = zeros(nSub, 1);
for s = 1:nSub
    for c = 1:nCyc
        labs = path(c, 1:7, s);
        n = 0;
        for r = 1:numel(targets)
            n = n + any(strcmp(labs, targets{r}));
        end
        n_hit(s) = n_hit(s) + (n >= k);
    end
end
end

function n_hit = count_region(path, name, prefix)
nCyc = size(path, 1);
nSub = size(path, 3);
target = [prefix name];
n_hit = zeros(nSub, 1);
for s = 1:nSub
    for c = 1:nCyc
        n_hit(s) = n_hit(s) + any(strcmp(path(c, 1:7, s), target));
    end
end
end

function report_percent(name, x, nCyc)
pct = 100 * x / nCyc;
fprintf('%s: %.2f \\pm %.2f %%\n', name, mean(pct), std(pct));
end

function report_asymmetry(name, x)
fprintf('%s asymmetry: %.3f \\pm %.3f, n(>0) %d/%d\n', ...
    name, mean(x), std(x), nnz(x > 0), numel(x));
end
