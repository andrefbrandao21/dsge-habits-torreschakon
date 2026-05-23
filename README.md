# Análise de Formação de Hábitos — Cap. 3 Torres Chacón (2016)

Modelo DSGE com hábitos de consumo resolvido via Dynare. Reproduz a Figura 3.1 e a Tabela de Momentos do livro.

---

## Requisitos

| Dependência | Versão | Instalação |
|---|---|---|
| MATLAB | R2024a ou superior | [mathworks.com](https://www.mathworks.com) |
| Dynare | 7.0 | [dynare.org/download](https://www.dynare.org/download/) — instalar em `C:\dynare\7.0` |
| VSCode | qualquer | [code.visualstudio.com](https://code.visualstudio.com) |
| Extensão MATLAB (VSCode) | qualquer | ID: `MathWorks.matlab` |

O Dynare deve estar instalado em `C:\dynare\7.0\matlab`. Se o caminho for diferente, ajuste a linha do `dynare_path` em [src/analise_habitos.m](src/analise_habitos.m#L40).

---

## Como rodar

**No VSCode:** `Ctrl+Shift+B`

**No terminal:**
```powershell
matlab -batch "cd('caminho\para\src'); analise_habitos"
```

---

## O que o script faz

| Bloco | O que executa |
|---|---|
| 1 | Calcula analiticamente o estado estacionário |
| 2 | Roda o modelo sem hábitos (φ = 0) via Dynare |
| 3 | Roda o modelo com hábitos (φ = 0.8) via Dynare |
| 4 | Varre φ ∈ {0, 0.2, 0.4, 0.6, 0.8} e plota IRFs comparativas |
| 5 | Computa e exporta tabela de momentos simulados |

---

## Estrutura do projeto

```
projeto/
├── src/
│   ├── analise_habitos.m      ← script principal (único arquivo que você edita)
│   └── model3_habits.mod      ← especificação do modelo DSGE (φ = 0.8)
├── output/
│   ├── figures/               ← irf_comparacao_habitos.png
│   ├── results/               ← CSVs de sensibilidade e momentos + .mat do Dynare
│   ├── logs/                  ← logs de execução do Dynare por variante
│   └── dynare_build/          ← artefatos de compilação (descartável)
├── .gitignore
└── README.md
```

### Outputs gerados

| Arquivo | Descrição |
|---|---|
| `output/figures/irf_comparacao_habitos.png` | Figura 3.1 — IRFs com e sem hábitos |
| `output/results/sensibilidade_phi.csv` | Impacto no consumo e investimento para cada φ |
| `output/results/momentos_comparados.csv` | Desvios padrão e razões σ_C/σ_Y para φ=0 e φ=0.8 |
| `output/results/*_results.mat` | Resultados completos do Dynare por variante |
| `output/logs/*.log` | Logs detalhados do Dynare (estado estacionário, eigenvalores) |

Todo o conteúdo de `output/` é **reproduzível**: apague e rode novamente para recriar.
