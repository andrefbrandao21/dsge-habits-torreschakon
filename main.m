% main.m — Análise de Formação de Hábitos (Torres Chacón, cap. 3)
clear; clc; close all;

proj_dir = fileparts(mfilename('fullpath'));
src_dir  = fullfile(proj_dir, 'src');
addpath(src_dir);

run(fullfile(src_dir, 'bloco0_config.m'));
run(fullfile(src_dir, 'bloco1_ss_analitico.m'));
run(fullfile(src_dir, 'bloco2_modelo_phi0.m'));
run(fullfile(src_dir, 'bloco3_modelo_phi08.m'));
run(fullfile(src_dir, 'bloco4_irfs.m'));
run(fullfile(src_dir, 'bloco5_momentos.m'));
run(fullfile(src_dir, 'bloco6_json.m'));
