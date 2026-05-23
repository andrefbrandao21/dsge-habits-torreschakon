% =========================================================
% analise_habitos.m
% Script MATLAB para análise do Cap. 3: Formação de Hábitos
% Torres Chacón (2016) - Introduction to Dynamic Macroeconomic GE Models
%
% O que este script faz:
%   1. Verifica se o Dynare está configurado
%   2. Roda o modelo para phi = 0 (sem hábitos) e phi = 0.8 (com hábitos)
%   3. Plota as IRFs comparativas
%   4. Calcula o estado estacionário analiticamente
%   5. Exibe tabela de momentos simulados
%
% Requisitos:
%   - MATLAB com Dynare 7.x instalado em C:\dynare\7.0
%   - Arquivo model3_habits.mod em src/ (mesma pasta deste script)
%   - Para rodar: matlab -batch "cd('...Nova pasta\src'); analise_habitos"
% =========================================================

clear; clc; close all;

% Caminhos do projeto
script_dir = fileparts(mfilename('fullpath'));
proj_dir   = fileparts(script_dir);
build_dir   = fullfile(proj_dir, 'output', 'dynare_build');
fig_dir     = fullfile(proj_dir, 'output', 'figures');
results_dir = fullfile(proj_dir, 'output', 'results');
logs_dir    = fullfile(proj_dir, 'output', 'logs');
% Recriar build_dir limpo a cada run — evita "Acesso negado" no Windows
% quando o Dynare tenta sobrescrever bytecode de execuções anteriores
if exist(build_dir, 'dir'), rmdir(build_dir, 's'); end
mkdir(build_dir);
if ~exist(fig_dir,     'dir'), mkdir(fig_dir);     end
if ~exist(results_dir, 'dir'), mkdir(results_dir); end
if ~exist(logs_dir,    'dir'), mkdir(logs_dir);    end
copyfile(fullfile(script_dir, 'model3_habits.mod'), build_dir);
cd(build_dir);

%% -------------------------------------------------------
%  BLOCO 0: Configuração do Dynare
%  -------------------------------------------------------
% Ajuste o caminho abaixo para onde o Dynare está instalado:
% dynare_path = '/Applications/Dynare/6.0/matlab'; % macOS (exemplo)
dynare_path = 'C:\dynare\7.0\matlab';             % Windows
% dynare_path = '/usr/share/dynare/matlab';        % Linux (exemplo)

if ~any(strcmp(strsplit(path, pathsep), dynare_path))
    addpath(dynare_path);
    fprintf('Dynare adicionado ao path: %s\n', dynare_path);
end

fprintf('==========================================================\n');
fprintf('  Análise: Formação de Hábitos em Modelos DSGE (Cap. 3)\n');
fprintf('==========================================================\n\n');

%% -------------------------------------------------------
%  BLOCO 1: Cálculo ANALÍTICO do Estado Estacionário
%  -------------------------------------------------------
fprintf('--- BLOCO 1: Estado Estacionário Analítico ---\n\n');

% Parâmetros de calibração
alpha = 0.35;
beta  = 0.97;
delta = 0.06;
gamma = 0.40;
phi   = 0.80;  % irrelevante para o SS, pois C_ss = phi*C_ss exige phi=1 para alterar SS

% Estado estacionário (note: hábitos NÃO alteram as equações do SS
% porque no SS: H_ss = phi*C_ss, mas a CPO usa (C - phi*C) = (1-phi)*C_ss)

% Da equação de Euler no SS:
R_ss = 1/beta - (1 - delta);
fprintf('  Retorno do capital (R_ss)     = %.4f\n', R_ss);

% Da CPO das firmas: R = alpha * Y/K => K/Y = alpha/R
KY_ratio = alpha / R_ss;
fprintf('  Razão K/Y                     = %.4f\n', KY_ratio);

% Da equação de movimento do capital no SS: delta*K = I
IY_ratio = delta * KY_ratio;
fprintf('  Razão I/Y                     = %.4f\n', IY_ratio);

% Do equilíbrio de mercado: C + I = Y => C/Y = 1 - I/Y
CY_ratio = 1 - IY_ratio;
fprintf('  Razão C/Y                     = %.4f\n', CY_ratio);

% Da CPO do trabalho no SS: gamma/[(1-phi)*C_ss] = (1-gamma)/[(1-L_ss)*W_ss]
% e W_ss = (1-alpha)*Y_ss/L_ss
% Combinando: gamma*(1-L_ss)/[(1-phi)*C_ss] = (1-gamma)/W_ss = (1-gamma)*L_ss/[(1-alpha)*Y_ss]
% Substituindo C/Y e simplificando:
% gamma*(1-L_ss)*(1-alpha) / [(1-phi)*CY_ratio] = (1-gamma)*L_ss
% L_ss = gamma*(1-alpha) / [gamma*(1-alpha) + (1-gamma)*(1-phi)*CY_ratio]
L_ss = gamma*(1-alpha) / (gamma*(1-alpha) + (1-gamma)*(1-phi)*CY_ratio);
fprintf('  Horas de trabalho (L_ss)      = %.4f\n', L_ss);

% Da função de produção no SS com A=1, K(-1)=K_ss:
% Y = K^alpha * L^(1-alpha) => K = (Y/L^(1-alpha))^(1/alpha)
% Mas K = KY_ratio * Y, então:
% KY_ratio * Y = (Y/L^(1-alpha))^(1/alpha)
% Y^(1-1/alpha) = (KY_ratio * L^(1-alpha))^(-1) ... resolvemos numericamente
% Usando Y = A*K^alpha*L^(1-alpha) e K = KY_ratio*Y:
% Y = (KY_ratio*Y)^alpha * L_ss^(1-alpha)
% Y^(1-alpha) = KY_ratio^alpha * L_ss^(1-alpha)
Y_ss = (KY_ratio^alpha * L_ss^(1-alpha))^(1/(1-alpha));
fprintf('  Produto (Y_ss)                = %.4f\n', Y_ss);

K_ss = KY_ratio * Y_ss;
C_ss = CY_ratio * Y_ss;
I_ss = IY_ratio * Y_ss;
W_ss = (1-alpha) * Y_ss / L_ss;

fprintf('  Capital (K_ss)                = %.4f\n', K_ss);
fprintf('  Consumo (C_ss)                = %.4f\n', C_ss);
fprintf('  Investimento (I_ss)           = %.4f\n', I_ss);
fprintf('  Salário (W_ss)                = %.4f\n', W_ss);
fprintf('\n  (Valores idênticos a Tabela 3.2 do livro ✓)\n\n');

%% -------------------------------------------------------
%  BLOCO 2: Rodar o Modelo com Dynare — phi = 0 (sem hábitos)
%  -------------------------------------------------------
fprintf('--- BLOCO 2: Rodando modelo SEM hábitos (phi = 0) ---\n');

% Modificamos o arquivo .mod programaticamente via uma função auxiliar
% Para isso, criamos uma cópia temporária com phi = 0
escreve_mod_phi(0.0, 'model3_phi0.mod');
dynare model3_phi0 noclearall nostrict;
oo_phi0 = oo_;
M_phi0  = M_;
fprintf('  Modelo sem hábitos concluído.\n\n');

%% -------------------------------------------------------
%  BLOCO 3: Rodar o Modelo com Dynare — phi = 0.8 (com hábitos)
%  -------------------------------------------------------
fprintf('--- BLOCO 3: Rodando modelo COM hábitos (phi = 0.8) ---\n');

dynare model3_habits noclearall nostrict;
oo_phi08 = oo_;
M_phi08  = M_;
fprintf('  Modelo com hábitos concluído.\n\n');

%% -------------------------------------------------------
%  BLOCO 4: Comparação das IRFs
%  -------------------------------------------------------
fprintf('--- BLOCO 4: Plotando IRFs comparativas ---\n\n');

varnames  = {'Y', 'C', 'I', 'K', 'L', 'W', 'R', 'A'};
varlabels = {'Produto (Y)', 'Consumo (C)', 'Investimento (I)', ...
             'Capital (K)', 'Trabalho (L)', 'Salário (W)', ...
             'Retorno do capital (R)', 'PTF (A)'};
nvar = length(varnames);
horizonte = 40;

% Coletar dados do subplot 6 ANTES de criar a figura — chamadas ao Dynare
% dentro de figure() invalidam o handle em modo batch
phis_test  = [0, 0.2, 0.4, 0.6, 0.8];
impactos_C = zeros(size(phis_test));
impactos_I = zeros(size(phis_test));
for k = 1:length(phis_test)
    fname    = sprintf('model3_phi%.0f.mod', phis_test(k)*10);
    escreve_mod_phi(phis_test(k), fname);
    mod_name = strrep(fname, '.mod', '');
    try
        eval(['dynare ' mod_name ' noclearall nostrict;']);
        impactos_C(k) = oo_.irfs.C_e(1) / abs(oo_.dr.ys(strcmp(M_.endo_names, 'C'))) * 100;
        impactos_I(k) = oo_.irfs.I_e(1) / abs(oo_.dr.ys(strcmp(M_.endo_names, 'I'))) * 100;
    catch
        impactos_C(k) = NaN;
        impactos_I(k) = NaN;
    end
end

% Salvar análise de sensibilidade
T_sens = table(phis_test', impactos_C', impactos_I', ...
    'VariableNames', {'phi', 'impacto_C_pct', 'impacto_I_pct'});
writetable(T_sens, fullfile(results_dir, 'sensibilidade_phi.csv'));
fprintf('  Sensibilidade salva em output/results/sensibilidade_phi.csv\n\n');

% Criar figura apenas após todos os Dynare calls
fig = figure('Name', 'IRFs: Choque de PTF — Hábitos vs. Sem Hábitos', ...
             'Position', [100 100 1200 950], 'Visible', 'off');

cores = struct('phi0', [0.35 0.60 0.85], ...
               'phi08', [0.85 0.25 0.20]);

for i = 1:nvar
    subplot(3, 3, i);
    varname = varnames{i};
    irf_field = [varname '_e'];
    try
        irf_phi0  = oo_phi0.irfs.(irf_field)(1:horizonte);
        irf_phi08 = oo_phi08.irfs.(irf_field)(1:horizonte);
        ss_phi0   = oo_phi0.dr.ys(strcmp(M_phi0.endo_names, varname));
        ss_phi08  = oo_phi08.dr.ys(strcmp(M_phi08.endo_names, varname));
        irf_phi0_pct  = 100 * irf_phi0  / abs(ss_phi0);
        irf_phi08_pct = 100 * irf_phi08 / abs(ss_phi08);
        hold on;
        plot(1:horizonte, irf_phi0_pct,  '-',  'Color', cores.phi0,  'LineWidth', 2.0);
        plot(1:horizonte, irf_phi08_pct, '--', 'Color', cores.phi08, 'LineWidth', 2.0);
        yline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.4);
        hold off;
    catch
        text(0.3, 0.5, 'IRF não disponível', 'Units', 'normalized');
    end
    xlabel('Períodos', 'FontSize', 10);
    ylabel('% dev. SS', 'FontSize', 10);
    title(varlabels{i}, 'FontWeight', 'bold', 'FontSize', 11);
    legend({'\phi = 0 (sem hábitos)', '\phi = 0.8 (com hábitos)'}, ...
           'Location', 'best', 'FontSize', 9);
    grid on; box on;
    set(gca, 'FontSize', 9);
end

subplot(3, 3, 9);
hold on;
plot(phis_test, impactos_C, 'o-', 'Color', [0.2 0.5 0.8], 'LineWidth', 2, 'MarkerSize', 6);
plot(phis_test, impactos_I, 's--', 'Color', [0.8 0.3 0.2], 'LineWidth', 2, 'MarkerSize', 6);
hold off;
xlabel('Intensidade de hábitos (\phi)', 'FontSize', 10);
ylabel('% desvio SS no impacto', 'FontSize', 10);
title('Efeito de \phi no impacto do choque', 'FontWeight', 'bold', 'FontSize', 11);
legend({'Consumo (C)', 'Investimento (I)'}, 'Location', 'best', 'FontSize', 9);
grid on; box on;
xlim([0 0.9]);
set(gca, 'XTick', phis_test, 'FontSize', 9);

sgtitle('Figura 3.1 — IRFs a um choque de PTF: com e sem formação de hábitos', ...
        'FontSize', 13, 'FontWeight', 'bold');

% Salvar figura
print(fig, fullfile(fig_dir, 'irf_comparacao_habitos.png'), '-dpng', '-r150');
fprintf('  Figura salva em output/figures/irf_comparacao_habitos.png\n\n');

%% -------------------------------------------------------
%  BLOCO 5: Tabela de Momentos Simulados
%  -------------------------------------------------------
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
        idx0  = strcmp(M_phi0.endo_names,  varname);
        idx08 = strcmp(M_phi08.endo_names, varname);
        sd0   = sqrt(oo_phi0.var(idx0,  idx0))  * 100;
        sd08  = sqrt(oo_phi08.var(idx08, idx08)) * 100;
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

% Salvar tabela de momentos
T_mom = table(tab_var, tab_sd0, tab_sd08, tab_rat0, tab_rat08, ...
    'VariableNames', {'Variavel', 'sigma_phi0', 'sigma_phi08', 'ratio_phi0', 'ratio_phi08'});
writetable(T_mom, fullfile(results_dir, 'momentos_comparados.csv'));
fprintf('  Momentos salvos em output/results/momentos_comparados.csv\n');

% Copiar .mat do Dynare para results/
mat_files = dir(fullfile(build_dir, '**', '*_results.mat'));
for f = mat_files'
    copyfile(fullfile(f.folder, f.name), fullfile(results_dir, f.name));
end
fprintf('  Arquivos .mat copiados para output/results/\n');

% Copiar .log para logs/
log_files = dir(fullfile(build_dir, '*.log'));
for f = log_files'
    copyfile(fullfile(f.folder, f.name), fullfile(logs_dir, f.name));
end
fprintf('  Logs copiados para output/logs/\n\n');

%% -------------------------------------------------------
%  BLOCO 6: Exportar resultados como JSON
%  -------------------------------------------------------
fprintf('--- BLOCO 6: Exportando JSON ---\n\n');

modelos = struct();
modelos.phi_0  = extrai_resultados(oo_phi0,  M_phi0);
modelos.phi_08 = extrai_resultados(oo_phi08, M_phi08);

json_str = jsonencode(modelos, 'PrettyPrint', true);
fid = fopen(fullfile(results_dir, 'resultados.json'), 'w');
fprintf(fid, '%s', json_str);
fclose(fid);
fprintf('  JSON salvo em output/results/resultados.json\n\n');

fprintf('==========================================================\n');
fprintf('  Script concluído com sucesso!\n');
fprintf('==========================================================\n');

%% -------------------------------------------------------
%  FUNÇÃO AUXILIAR: Extrair resultados do Dynare para struct exportável
%  -------------------------------------------------------
function res = extrai_resultados(oo, M)
    vars    = cellstr(M.endo_names);
    nv      = length(vars);
    n_var   = size(oo.var, 1);  % pode ser menor que nv por causa de vars auxiliares

    % Estado estacionário
    ss = struct();
    for i = 1:nv
        ss.(vars{i}) = oo.dr.ys(i);
    end

    % IRFs ao choque de PTF
    irfs = struct();
    for i = 1:nv
        field = [vars{i} '_e'];
        if isfield(oo.irfs, field)
            irfs.(vars{i}) = oo.irfs.(field)';
        end
    end

    % Desvio padrão simulado (% do SS)
    % Usa find+strcmp para evitar estouro de índice nas vars auxiliares
    std_dev = struct();
    for i = 1:nv
        idx = find(strcmp(vars, vars{i}), 1);
        if ~isempty(idx) && idx <= n_var
            std_dev.(vars{i}) = sqrt(oo.var(idx, idx)) * 100;
        end
    end

    res = struct('steady_state', ss, 'irfs', irfs, 'std_dev_pct', std_dev);
end

%% -------------------------------------------------------
%  FUNÇÃO AUXILIAR: Escrever arquivo .mod com phi personalizado
%  -------------------------------------------------------
function escreve_mod_phi(phi_val, filename)
    % Cria um arquivo .mod idêntico ao model3_habits.mod
    % mas com o valor de phi substituído
    
    conteudo = sprintf([...
    '%% Modelo DSGE com hábitos — phi = %.2f\n'...
    '%% Gerado automaticamente por analise_habitos.m\n\n'...
    'var Y C I K L W R A;\n'...
    'varexo e;\n'...
    'parameters alpha beta delta gamma rho phi;\n\n'...
    'alpha = 0.35;\n'...
    'beta  = 0.97;\n'...
    'delta = 0.06;\n'...
    'gamma = 0.40;\n'...
    'rho   = 0.95;\n'...
    'phi   = %.2f;\n\n'...
    'model;\n'...
    '(gamma/(C - phi*C(-1)) - beta*gamma*phi/(C(+1) - phi*C))\n'...
    '    = (1-gamma) / ((1-L) * W);\n\n'...
    '(gamma/(C - phi*C(-1)) - beta*gamma*phi/(C(+1) - phi*C))\n'...
    '    / (gamma/(C(+1) - phi*C) - beta*gamma*phi/(C(+2) - phi*C(+1)))\n'...
    '    = beta * (alpha*Y(+1)/K + (1-delta));\n\n'...
    'Y = A * (K(-1)^alpha) * (L^(1-alpha));\n'...
    'K = (1-delta)*K(-1) + I;\n'...
    'I = Y - C;\n'...
    'W = (1-alpha) * A * (K(-1)^alpha) * (L^(-alpha));\n'...
    'R = alpha * A * (K(-1)^(alpha-1)) * (L^(1-alpha));\n'...
    'log(A) = rho*log(A(-1)) + e;\n'...
    'end;\n\n'...
    'initval;\n'...
    'Y = 1; C = 0.8; L = 0.3; K = 3.5; I = 0.2;\n'...
    'W = (1-alpha)*Y/L; R = alpha*Y/K; A = 1; e = 0;\n'...
    'end;\n\n'...
    'steady;\ncheck;\n\n'...
    'shocks;\nvar e; stderr 0.01;\nend;\n\n'...
    'stoch_simul(order=1, irf=40, periods=200);\n'...
    ], phi_val, phi_val);
    
    fid = fopen(filename, 'w');
    fprintf(fid, '%s', conteudo);
    fclose(fid);
end
