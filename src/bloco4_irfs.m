% bloco4_irfs.m — Sensibilidade em phi e figura de IRFs comparativas
% Recebe do workspace: oo_phi0, M_phi0, oo_phi08, M_phi08, results_dir, fig_dir

fprintf('--- BLOCO 4: Plotando IRFs comparativas ---\n\n');

varnames  = {'Y', 'C', 'I', 'K', 'L', 'W', 'R', 'A'};
varlabels = {'Produto (Y)', 'Consumo (C)', 'Investimento (I)', ...
             'Capital (K)', 'Trabalho (L)', 'Salário (W)', ...
             'Retorno do capital (R)', 'PTF (A)'};
nvar      = length(varnames);
horizonte = 40;

% Coletar dados de sensibilidade antes de criar figura — chamadas ao Dynare
% dentro de figure() invalidam o handle em modo batch
cd(build_dir);
phis_test  = [0, 0.2, 0.4, 0.6, 0.8];
impactos_C = zeros(size(phis_test));
impactos_I = zeros(size(phis_test));
for k = 1:length(phis_test)
    fname    = sprintf('model3_sens_phi%.0f.mod', phis_test(k)*10);
    escreve_mod_phi(phis_test(k), fname);
    mod_name = strrep(fname, '.mod', '');
    try
        dynare(mod_name, 'noclearall', 'nostrict');
        impactos_C(k) = oo_.irfs.C_e(1) / abs(oo_.dr.ys(strcmp(M_.endo_names, 'C'))) * 100;
        impactos_I(k) = oo_.irfs.I_e(1) / abs(oo_.dr.ys(strcmp(M_.endo_names, 'I'))) * 100;
    catch
        impactos_C(k) = NaN;
        impactos_I(k) = NaN;
    end
end

T_sens = table(phis_test', impactos_C', impactos_I', ...
    'VariableNames', {'phi', 'impacto_C_pct', 'impacto_I_pct'});
writetable(T_sens, fullfile(results_dir, 'sensibilidade_phi.csv'));
fprintf('  Sensibilidade salva em output/results/sensibilidade_phi.csv\n\n');

% Criar figura após todos os Dynare calls
fig = figure('Name', 'IRFs: Choque de PTF — Hábitos vs. Sem Hábitos', ...
             'Position', [100 100 1200 950], 'Visible', 'off');

cores = struct('phi0', [0.35 0.60 0.85], 'phi08', [0.85 0.25 0.20]);

for i = 1:nvar
    subplot(3, 3, i);
    varname   = varnames{i};
    irf_field = [varname '_e'];
    try
        irf_phi0  = oo_phi0.irfs.(irf_field)(1:horizonte);
        irf_phi08 = oo_phi08.irfs.(irf_field)(1:horizonte);
        ss_phi0   = oo_phi0.dr.ys(strcmp(M_phi0.endo_names, varname));
        ss_phi08  = oo_phi08.dr.ys(strcmp(M_phi08.endo_names, varname));
        hold on;
        plot(1:horizonte, 100*irf_phi0 /abs(ss_phi0),  '-',  'Color', cores.phi0,  'LineWidth', 2.0);
        plot(1:horizonte, 100*irf_phi08/abs(ss_phi08), '--', 'Color', cores.phi08, 'LineWidth', 2.0);
        yline(0, 'k-', 'LineWidth', 0.5, 'Alpha', 0.4);
        hold off;
    catch
        text(0.3, 0.5, 'IRF não disponível', 'Units', 'normalized');
    end
    xlabel('Períodos', 'FontSize', 10);
    ylabel('% dev. SS', 'FontSize', 10);
    title(varlabels{i}, 'FontWeight', 'bold', 'FontSize', 11);
    legend({'\phi = 0 (sem hábitos)', '\phi = 0.8 (com hábitos)'}, 'Location', 'best', 'FontSize', 9);
    grid on; box on;
    set(gca, 'FontSize', 9);
end

subplot(3, 3, 9);
hold on;
plot(phis_test, impactos_C, 'o-',  'Color', [0.2 0.5 0.8], 'LineWidth', 2, 'MarkerSize', 6);
plot(phis_test, impactos_I, 's--', 'Color', [0.8 0.3 0.2], 'LineWidth', 2, 'MarkerSize', 6);
hold off;
xlabel('Intensidade de hábitos (\phi)', 'FontSize', 10);
ylabel('% desvio SS no impacto', 'FontSize', 10);
title('Efeito de \phi no impacto do choque', 'FontWeight', 'bold', 'FontSize', 11);
legend({'Consumo (C)', 'Investimento (I)'}, 'Location', 'best', 'FontSize', 9);
xlim([0 0.9]);
set(gca, 'XTick', phis_test, 'FontSize', 9);
grid on; box on;

sgtitle('Figura 3.1 — IRFs a um choque de PTF: com e sem formação de hábitos', ...
        'FontSize', 13, 'FontWeight', 'bold');

print(fig, fullfile(fig_dir, 'irf_comparacao_habitos.png'), '-dpng', '-r150');
fprintf('  Figura salva em output/figures/irf_comparacao_habitos.png\n\n');
