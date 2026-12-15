# AI Labs · Stock Analysis (plugin de Claude Code)

Marketplace amb un plugin, `stock-analysis`:

| Component | Nom | Què fa |
|---|---|---|
| Skill | `stock-analysis:stock-report` | Genera un informe HTML d'una empresa (producte, direcció, financers, analistes) |
| Subagent | `stock-analysis:stock-picker` | Compara 2 o més accions amb la skill anterior, puntua i recomana |
| Hook | `PostToolUse` sobre `Write` | Obre l'informe al navegador quan es desa a `outputs/` |

Els informes es desen a la carpeta `outputs/` del directori des d'on executes Claude Code.

## Instal·lació

Cal publicar aquest directori com a repositori de GitHub (o qualsevol repositori Git). Després, des de Claude Code:

```
/plugin marketplace add <usuari-o-org>/<repo>
/plugin install stock-analysis@ai-labs-stock-analysis
```

Per provar-lo en local sense publicar-lo:

```
/plugin marketplace add /ruta/a/stock-analysis-marketplace
/plugin install stock-analysis@ai-labs-stock-analysis
```

Per carregar el plugin només en una sessió, sense instal·lar-lo:

```
claude --plugin-dir ./plugins/stock-analysis
```

## Ús

```
/stock-analysis:stock-report NVDA
```

O en llenguatge natural: «compara NVDA i AMD» (activa el subagent `stock-picker`).

## Notes

- El hook només obre fitxers `outputs/*-stock-report-*.html`. Per desactivar-lo: `export STOCK_ANALYSIS_NO_OPEN=1`.
- L'obertura funciona a macOS (`open`) i Linux amb entorn gràfic (`xdg-open`). A Windows (Git Bash) és best-effort i no està provat. Si no hi ha opener, el hook no fa res.
- Si tens `jq` el hook l'usa; si no, fa servir `sed`. No cal cap altra dependència.
- Les skills fan cerques web (`WebSearch`/`WebFetch`); cada usuari ha de tenir aquestes eines disponibles.
- Els informes són informatius i no constitueixen assessorament d'inversió.

## Estructura

```
.claude-plugin/marketplace.json      catàleg (un plugin)
plugins/stock-analysis/
  .claude-plugin/plugin.json         manifest
  skills/stock-report/SKILL.md
  agents/stock-picker.md
  hooks/hooks.json
  scripts/open-report.sh
```
