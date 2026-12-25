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

## Exceções Temporárias Documentadas

- **`windows-arm64` (ponto fixo por `.obj`):** o `lld-link` (testado em `21.1.8` e `23.1.8`) é não-determinístico em COFF-ARM64 ao linkar `LLVMAArch64CodeGen.lib` estaticamente (símbolos C++ duplicados `<lambda_0>`/`<lambda_1>` em `AArch64{O0PreLegalizer,PreLegalizer,PostLegalizer}Combiner` e `PostLegalizerLowering`), mesmo com `/Brepro`, `/threads:1` e `/OPT:NOREF /OPT:NOICF` (evidência: run `51848861178`). Nenhum byte divergente pertence à Sibe. Apenas nesse alvo, o ponto fixo é validado comparando a lista, a quantidade (falha se vazia) e o SHA-256 de todos os arquivos `.obj` emitidos por `stage2` e `stage3` em diretórios `LOCALAPPDATA` isolados; `stage3/sibe.exe`, `arch_probe.sib`, suíte completa e exemplos executam nativamente no `windows-11-arm`. Os outros 7 alvos exigem `stage2 == stage3` binário.
- **`windows-x86` (`stage1` cross-compilado, `TODO(post-0.2.0)`):** o binário `0.1.1` `sibe-windows-x86.exe` possui o bug de zero-extensão de `INVALID_HANDLE_VALUE` em 32 bits; apenas o `stage1` é cross-compilado a partir do compilador corrigido no host `x86_64`, enquanto `stage2`, `stage3`, suíte e exemplos executam nativamente em 32 bits.
- **`macos-x86_64` (`stage1` cross-compilado, `TODO(post-0.2.0)`):** o binário `0.1.1` `sibe-macos-x86_64` imprime versão vazia (`"sibe "`) e cai com `Bus error: 10`; apenas o objeto `stage1-macos-x86_64.o` é cross-compilado no host Linux `x86_64` com o compilador corrigido, enquanto `stage2`, `stage3`, suíte e exemplos executam nativamente no `macos-15-intel`.
