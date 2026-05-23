// =========================================================
// Model 3: DSGE com Formação de Hábitos de Consumo
// Baseado no Cap. 3 de Torres Chacón (2016)
// U[C(t) - phi*C(t-1), 1-L(t)]
//
// Arquivo: model3_habits.mod
// Uso: dynare model3_habits.mod
// =========================================================

// ----------------------------------------------------------
// 1. VARIÁVEIS ENDÓGENAS
// ----------------------------------------------------------
var Y    // Produto
    C    // Consumo
    I    // Investimento
    K    // Estoque de capital
    L    // Horas trabalhadas
    W    // Salário real
    R    // Retorno real do capital
    A;   // Produtividade Total dos Fatores (PTF)

// ----------------------------------------------------------
// 2. VARIÁVEIS EXÓGENAS (choques)
// ----------------------------------------------------------
varexo e;   // Choque de PTF

// ----------------------------------------------------------
// 3. PARÂMETROS
// ----------------------------------------------------------
parameters alpha   // Participação do capital na produção
           beta    // Fator de desconto intertemporal
           delta   // Taxa de depreciação do capital
           gamma   // Peso do consumo na utilidade
           rho     // Autocorrelação da PTF
           phi;    // Intensidade dos hábitos de consumo

// ----------------------------------------------------------
// 4. CALIBRAÇÃO
// ----------------------------------------------------------
alpha = 0.35;   // Participação do capital ~ 35% (padrão na literatura)
beta  = 0.97;   // Beta anual; implicação: R_ss = 1/beta - (1-delta) ~ 0.09
delta = 0.06;   // Depreciação anual de 6%
gamma = 0.40;   // Participação do consumo na utilidade
rho   = 0.95;   // Alta persistência da PTF (padrão RBC)
phi   = 0.80;   // Persistência de hábitos (estimativas: 0.54-0.85 na lit.)
                // phi=0 => modelo canônico sem hábitos
                // phi=0.8 => calibração central deste capítulo

// ----------------------------------------------------------
// 5. EQUAÇÕES DO MODELO
//
// Derivação das CPOs:
//
// Utilidade: U = gamma*ln(C - phi*C(-1)) + (1-gamma)*ln(1-L)
//
// Lambda_t = gamma/(C - phi*C(-1)) - beta*gamma*phi/(C(+1) - phi*C)
//            [Lagrangeano em relação a C_t]
//
// CPO (L_t): Lambda_t = (1-gamma)/[(1-L_t)*W_t]
// CPO (K_t): Lambda_t = beta*Lambda(+1)*(R(+1) + 1 - delta)
// ----------------------------------------------------------
model;

    // [1] Condição de oferta de trabalho
    //     Iguala desutilidade marginal do trabalho ao retorno marginal
    (gamma/(C - phi*C(-1)) - beta*gamma*phi/(C(+1) - phi*C))
        = (1-gamma) / ((1-L) * W);

    // [2] Equação de Euler (decisão de consumo-poupança intertemporal)
    //     Nota: com hábitos, envolve C(t-1), C(t), C(t+1), C(t+2)
    (gamma/(C - phi*C(-1)) - beta*gamma*phi/(C(+1) - phi*C))
        / (gamma/(C(+1) - phi*C) - beta*gamma*phi/(C(+2) - phi*C(+1)))
        = beta * (alpha*Y(+1)/K + (1-delta));

    // [3] Função de produção Cobb-Douglas
    Y = A * (K(-1)^alpha) * (L^(1-alpha));

    // [4] Lei de movimento do capital
    K = (1-delta)*K(-1) + I;

    // [5] Equilíbrio do mercado de bens (sem governo)
    I = Y - C;

    // [6] Salário real (CPO das firmas)
    W = (1-alpha) * A * (K(-1)^alpha) * (L^(-alpha));

    // [7] Retorno do capital (CPO das firmas)
    R = alpha * A * (K(-1)^(alpha-1)) * (L^(1-alpha));

    // [8] Processo AR(1) para a PTF (em log)
    log(A) = rho*log(A(-1)) + e;

end;

// ----------------------------------------------------------
// 6. VALORES INICIAIS (para o algoritmo de estado estacionário)
// ----------------------------------------------------------
initval;
    Y = 1;
    C = 0.8;
    L = 0.3;
    K = 3.5;
    I = 0.2;
    W = (1-alpha)*Y/L;
    R = alpha*Y/K;
    A = 1;
    e = 0;
end;

// ----------------------------------------------------------
// 7. CÁLCULO DO ESTADO ESTACIONÁRIO
// ----------------------------------------------------------
steady;

// ----------------------------------------------------------
// 8. VERIFICAÇÃO DAS CONDIÇÕES BLANCHARD-KAHN
//    (condições para existência e unicidade de equilíbrio)
// ----------------------------------------------------------
check;

// ----------------------------------------------------------
// 9. ESPECIFICAÇÃO DOS CHOQUES
// ----------------------------------------------------------
shocks;
    var e; stderr 0.01;   // Desvio padrão do choque de PTF = 1%
end;

// ----------------------------------------------------------
// 10. SIMULAÇÃO ESTOCÁSTICA
//     Dynare resolve o modelo por perturbação de 1ª ordem (linear)
//     e computa: IRFs, momentos, decomposição de variância
// ----------------------------------------------------------
stoch_simul(order=1, irf=40, periods=200);
