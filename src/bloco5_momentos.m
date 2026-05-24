% bloco5_momentos.m — Momentos simulados, CSVs e cópia de artefatos
% Recebe do workspace: varnames, nvar, oo_phi0, M_phi0, oo_phi08, M_phi08,
%                      results_dir, logs_dir, build_dir

fprintf('--- BLOCO 5: Momentos Simulados ---\n\n');

fprintf('%-15s  %10s  %10s  %10s  %10s\n', ...
    'Variável', 'σ (φ=0)', 'σ (φ=0.8)', 'σ_C/σ_Y(φ=0)', 'σ_C/σ_Y(φ=0.8)');
fprintf('%s\n', repmat('-', 1, 60));

tab_var   = varnames';
tab_sd0   = nan(nvar, 1);
tab_sd08  = nan(nvar, 1);
tab_rat0  = nan(nvar, 1);
tab_rat08 = nan(nvar, 1);

for i = 1:nvar
    varname = varnames{i};
    try
        idx0   = strcmp(M_phi0.endo_names,  varname);
        idx08  = strcmp(M_phi08.endo_names, varname);
        sd0    = sqrt(oo_phi0.var(idx0,  idx0))  * 100;
        sd08   = sqrt(oo_phi08.var(idx08, idx08)) * 100;
        idxY0  = strcmp(M_phi0.endo_names,  'Y');
        idxY08 = strcmp(M_phi08.endo_names, 'Y');
        sdY0   = sqrt(oo_phi0.var(idxY0,  idxY0))  * 100;
        sdY08  = sqrt(oo_phi08.var(idxY08, idxY08)) * 100;
        tab_sd0(i)   = sd0;
        tab_sd08(i)  = sd08;
        tab_rat0(i)  = sd0  / sdY0;
        tab_rat08(i) = sd08 / sdY08;
        fprintf('%-15s  %10.4f  %10.4f  %10.4f  %10.4f\n', ...
            varname, sd0, sd08, sd0/sdY0, sd08/sdY08);
    catch
        fprintf('%-15s  %10s  %10s\n', varname, 'n/d', 'n/d');
    end
end

fprintf('\nNota: σ em %% desvio do estado estacionário.\n');
fprintf('Resultado esperado: com hábitos, σ_C↓ e σ_I↑ relativo ao produto.\n\n');

T_mom = table(tab_var, tab_sd0, tab_sd08, tab_rat0, tab_rat08, ...
    'VariableNames', {'Variavel', 'sigma_phi0', 'sigma_phi08', 'ratio_phi0', 'ratio_phi08'});
writetable(T_mom, fullfile(results_dir, 'momentos_comparados.csv'));
fprintf('  Momentos salvos em output/results/momentos_comparados.csv\n');

mat_files = dir(fullfile(build_dir, '**', '*_results.mat'));
for f = mat_files'
    copyfile(fullfile(f.folder, f.name), fullfile(results_dir, f.name));
end
fprintf('  Arquivos .mat copiados para output/results/\n');

log_files = dir(fullfile(build_dir, '*.log'));
for f = log_files'
    copyfile(fullfile(f.folder, f.name), fullfile(logs_dir, f.name));
end
fprintf('  Logs copiados para output/logs/\n\n');
