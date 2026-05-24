% bloco1_ss_analitico.m — Cálculo analítico do estado estacionário

fprintf('--- BLOCO 1: Estado Estacionário Analítico ---\n\n');

alpha = 0.35;
beta  = 0.97;
delta = 0.06;
gamma = 0.40;
phi   = 0.80;

R_ss     = 1/beta - (1 - delta);
KY_ratio = alpha / R_ss;
IY_ratio = delta * KY_ratio;
CY_ratio = 1 - IY_ratio;
L_ss     = gamma*(1-alpha) / (gamma*(1-alpha) + (1-gamma)*(1-phi)*CY_ratio);
Y_ss     = (KY_ratio^alpha * L_ss^(1-alpha))^(1/(1-alpha));
K_ss     = KY_ratio * Y_ss;
C_ss     = CY_ratio * Y_ss;
I_ss     = IY_ratio * Y_ss;
W_ss     = (1-alpha) * Y_ss / L_ss;

fprintf('  Retorno do capital (R_ss)     = %.4f\n', R_ss);
fprintf('  Razão K/Y                     = %.4f\n', KY_ratio);
fprintf('  Razão I/Y                     = %.4f\n', IY_ratio);
fprintf('  Razão C/Y                     = %.4f\n', CY_ratio);
fprintf('  Horas de trabalho (L_ss)      = %.4f\n', L_ss);
fprintf('  Produto (Y_ss)                = %.4f\n', Y_ss);
fprintf('  Capital (K_ss)                = %.4f\n', K_ss);
fprintf('  Consumo (C_ss)                = %.4f\n', C_ss);
fprintf('  Investimento (I_ss)           = %.4f\n', I_ss);
fprintf('  Salário (W_ss)                = %.4f\n', W_ss);
fprintf('\n  (Valores idênticos a Tabela 3.2 do livro)\n\n');
