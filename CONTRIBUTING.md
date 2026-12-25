# Contribuindo com a Sibe

## Fluxo de Branches

- `feat/*`: desenvolvimento em branch local ou em fork. Não enviar para o repositório principal.
- `nightly`: branch de integração contínua, sempre verde. Recebe funcionalidades prontas e refinamentos.
- `rc/*`: criada a partir de um commit da `nightly`, restrita apenas a correções.
- `main`: recebe uma `rc/*` que permaneceu 2 semanas sem mudanças com a CI verde (cada correção reinicia a contagem).

## Regra de CI e Alvos Publicados

Verde significa: todos os alvos publicados compilam e passam a suíte. Alvo novo no release entra também na CI.

Em cada alvo publicado em `.github/workflows/release.yml`, o workflow `.github/workflows/ci.yml` deve:

1. Baixar o compilador de bootstrap da última release publicada com verificação de SHA-256.
2. Compilar `stage1`, `stage2` e `stage3` nativamente e validar o ponto fixo (`stage2 == stage3`).
3. Confirmar a arquitetura do binário nativo gerado e executar toda a suíte de testes e exemplos sem pular testes nem mascarar falhas.
