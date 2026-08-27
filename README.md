# 🌗 Shadow Mapping Demo — Godot 4.x

Demonstração pedagógica, 100% procedural (sem `.tscn` manual), de como funciona a técnica de **Shadow Mapping** em tempo real usando o motor **Godot Engine 4.x**.

Toda a cena — chão, objetos, luz, câmera e um HUD de depuração — é montada via código GDScript a partir de um único nó `Node3D`, o que facilita entender exatamente **quais propriedades importam** para o funcionamento de sombras dinâmicas.

![Godot](https://img.shields.io/badge/Godot-4.x-478cbf?logo=godotengine&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)
![GDScript](https://img.shields.io/badge/language-GDScript-355570)

---

## 📸 Visão geral

A cena contém:

- **Chão** (`MeshInstance3D` + `PlaneMesh`) — superfície receptora de sombra.
- **Cilindro e caixa flutuantes** (`CSGCylinder3D` e `CSGBox3D`) — geradores de sombra, em rotação contínua.
- **Sol** (`DirectionalLight3D`) — com `shadow_enabled = true` e parâmetros de *bias* ajustados.
- **Câmera** posicionada em ângulo para observar a projeção das sombras no chão.
- **HUD em tempo real** exibindo o vetor normal do chão, a direção da luz e o ângulo entre eles.
- **Gizmo 3D** (seta amarela) representando visualmente o vetor normal da superfície.

---

## 🎯 Objetivo pedagógico

O projeto foi criado para ilustrar, na prática, os conceitos centrais do *Shadow Mapping*:

- A diferença entre o **passe de profundidade** (do ponto de vista da luz) e o **passe de câmera** (renderização normal).
- O papel do **frustum da luz** e das *cascatas* (PSSM / `SHADOW_PARALLEL_4_SPLITS`) no cálculo de sombras direcionais.
- Por que o **shadow bias** e o **normal bias** existem, e os artefatos visuais que ocorrem quando mal ajustados:
  - **Shadow Acne** — ruído/listras causadas por bias insuficiente.
  - **Peter Panning** — sombra "descolada" do objeto por bias excessivo.
- Como a **direção da luz em relação à normal da superfície** afeta o comprimento e a nitidez das sombras.

---

## 🕹️ Como executar

1. Clone este repositório:
   ```bash
   git clone https://github.com/seu-usuario/shadow-mapping-godot-demo.git
   ```
2. Abra o projeto no **Godot Engine 4.x** (recomendado: 4.2 ou superior).
3. Crie uma cena com um nó raiz `Node3D` e anexe o script `shadow_mapping_demo.gd` a ele (ou abra a cena já pronta, se incluída no repositório).
4. Rode com **F6** (Run Current Scene) ou **F5** (Run Project).

Nenhuma configuração adicional é necessária — toda a cena é montada em runtime dentro de `_ready()`.

---

## 🧪 Experimentos sugeridos

Para reforçar o aprendizado, edite os valores no script e observe o resultado:

| Experimento | O que alterar | O que observar |
|---|---|---|
| Provocar *Shadow Acne* | `sun.shadow_bias = 0.001` | Ruído/listras na superfície iluminada do chão |
| Provocar *Peter Panning* | `sun.shadow_bias = 0.5` | Sombra "flutuando", descolada da base dos objetos |
| Resolução da Shadow Map | `sun.directional_shadow_max_distance` (reduzir) | Sombras mais nítidas, pois a área coberta pela shadow map diminui |
| Comparar modos de split | `SHADOW_PARALLEL_4_SPLITS` → `SHADOW_ORTHOGONAL` | Diferença de nitidez entre sombras próximas e distantes da câmera |
| Ângulo da luz | `sun.rotation_degrees` | Sombras mais longas/curtas conforme o ângulo luz-normal (visível no HUD) |

---

## 📁 Estrutura do projeto

```
shadow-mapping-godot-demo/
├── shadow_mapping_demo.gd     # Script principal (autocontido)
├── README.md
└── LICENSE
```

---

## 🔧 Requisitos

- Godot Engine **4.x** (testado em 4.2+)
- Nenhuma dependência externa ou addon necessário

---

## 📚 Conceitos relacionados

- [Documentação oficial — DirectionalLight3D](https://docs.godotengine.org/en/stable/classes/class_directionallight3d.html)
- [Documentação oficial — Shadow Mapping (Godot Rendering)](https://docs.godotengine.org/en/stable/tutorials/3d/lights_and_shadows.html)
- Shadow Mapping (técnica clássica, Lance Williams, 1978)
- Percentage Closer Filtering (PCF) e Parallel Split Shadow Maps (PSSM)

---

## 🤝 Contribuições

Sugestões, correções e extensões pedagógicas (como uma segunda cena comparando *Planar Shadow Projection*) são bem-vindas via *pull request* ou *issue*.

---

## 📄 Licença

Este projeto está licenciado sob a licença MIT — sinta-se livre para usar, modificar e distribuir para fins educacionais.
