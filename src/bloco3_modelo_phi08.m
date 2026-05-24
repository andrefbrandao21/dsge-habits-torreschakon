% bloco3_modelo_phi08.m — Modelo com hábitos (phi = 0.8)

fprintf('--- BLOCO 3: Rodando modelo COM hábitos (phi = 0.8) ---\n');

cd(build_dir);
dynare model3_habits noclearall nostrict;
oo_phi08 = oo_;
M_phi08  = M_;

fprintf('  Modelo com hábitos concluído.\n\n');
