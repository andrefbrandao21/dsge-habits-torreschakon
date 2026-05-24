% bloco2_modelo_phi0.m — Modelo sem hábitos (phi = 0)

fprintf('--- BLOCO 2: Rodando modelo SEM hábitos (phi = 0) ---\n');

cd(build_dir);
escreve_mod_phi(0.0, 'model3_phi0.mod');
dynare model3_phi0 noclearall nostrict;
oo_phi0 = oo_;
M_phi0  = M_;

fprintf('  Modelo sem hábitos concluído.\n\n');
