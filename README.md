<p align="center">
  <img src="assets/banner.svg" alt="zapdesk — WhatsApp Web como app de verdade no Mac e no Windows" width="100%">
</p>

<p align="center">
  <img alt="WhatsApp Web" src="https://img.shields.io/badge/WhatsApp_Web-25D366?style=for-the-badge&logo=whatsapp&logoColor=white">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-000000?style=for-the-badge&logo=apple&logoColor=white">
  <img alt="Windows" src="https://img.shields.io/badge/Windows-0078D4?style=for-the-badge&logo=windows11&logoColor=white">
  <img alt="Google Chrome" src="https://img.shields.io/badge/Chrome-4285F4?style=for-the-badge&logo=googlechrome&logoColor=white">
  <img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-075E54?style=for-the-badge">
</p>

<p align="center">
  <b>Feito para quem acha ruim usar o WhatsApp no navegador e lento usar o app desktop.</b><br>
  O zapdesk junta o melhor dos dois: a leveza do WhatsApp Web numa janela própria,<br>
  com ícone no Dock / barra de tarefas, <kbd>⌘</kbd>+<kbd>Tab</kbd> / <kbd>Alt</kbd>+<kbd>Tab</kbd> e notificações.
</p>

---

## O que é

O **zapdesk** instala o **próprio WhatsApp Web** como app no seu computador, usando o recurso oficial do
Google Chrome de "instalar página como app". Não é cliente alternativo, não usa API não oficial e não vincula
nenhum aparelho estranho ao seu número: por baixo, é exatamente o `web.whatsapp.com` que você já usa.

|                         | Aba do navegador | App desktop oficial | **zapdesk** |
|-------------------------|:----------------:|:-------------------:|:-----------:|
| Janela e ícone próprios | ❌ | ✅ | ✅ |
| Estabilidade do Web     | ✅ | varia | ✅ |
| Some no meio das abas   | sim | não | não |
| Risco para o número     | nenhum | nenhum | nenhum |
| Rascunho pelo terminal  | ❌ | ❌ | ✅ |

## Instalar em 1 minuto

Requisito: **Google Chrome**. Baixe este repositório
(<kbd>Code</kbd> → <kbd>Download ZIP</kbd>, ou `git clone`) e rode:

### macOS

```bash
cd zapdesk/macos
./install.sh
```

### Windows

```powershell
cd zapdesk\windows
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

O instalador coloca o comando `zapdesk` no terminal e abre o WhatsApp Web no Chrome. Lá:

1. Confira o **perfil do Chrome** (canto superior direito) e entre com o QR code.
2. Menu **⋮ → Transmitir, salvar e compartilhar → Instalar página como app**.
3. Na janelinha, **dê o nome que quiser** (ex.: `WhatsApp`): é ele que aparece no título da janela. → **Instalar**.
4. Fixe o ícone: **Dock** (botão direito → Opções → Manter no Dock) ou **barra de tarefas** (botão direito → Fixar).

> **Sem terminal?** Só os passos 1–4 já bastam. O comando é um extra.

## Uso

```bash
zapdesk            # abre o app
zapdesk status     # mostra se está instalado e em qual perfil do Chrome
```

### Extra: rascunho pronto

Abre a conversa com a mensagem **já digitada**. Você confere e aperta <kbd>Enter</kbd>. Nada é enviado sozinho.
Útil para colar textos longos, mensagens montadas por script ou por assistentes de IA.

```bash
zapdesk -p 51999998888 "Oi! Segue o orçamento"     # direto na conversa
zapdesk "Bom dia, pessoal"                           # escolhe o contato na tela
pbpaste | zapdesk -p 51999998888                     # texto pela entrada padrão (Mac)
zapdesk -c -p 51999998888                            # texto da área de transferência
```

- Número: DDD + número. O `55` entra sozinho; celular com 8 dígitos ganha o 9.
- Quebras de linha, acentos, emoji e `*negrito*` são preservados.
- O WhatsApp Web só permite **uma janela ativa**: o rascunho abre numa janela própria, e o app principal mostra
  "Usar nesta janela". Depois de enviar, feche o rascunho e clique nesse botão.

### Vários perfis do Chrome

```bash
zapdesk profiles               # lista: pasta <TAB> nome
zapdesk use "Profile 3"        # fixa o perfil que tem o WhatsApp
```

## Perguntas rápidas

<details>
<summary><b>Isso é seguro? Posso ser bloqueado?</b></summary>

É o WhatsApp Web oficial, aberto pelo Chrome numa janela de app. Não há automação de envio, robô nem
biblioteca não oficial: o risco é o mesmo de usar o WhatsApp Web numa aba.
</details>

<details>
<summary><b>Dá para mudar o nome que aparece na janela?</b></summary>

Sim, na hora de instalar (passo 3). Se já instalou, desinstale em `chrome://apps` e instale de novo com o nome novo.
</details>

<details>
<summary><b>Funciona no Safari, Edge, Arc ou Brave?</b></summary>

O comando `zapdesk` é feito para o Google Chrome. No Safari (macOS 14+) dá para fazer o equivalente manualmente:
**Arquivo → Adicionar ao Dock** em `web.whatsapp.com`.
</details>

<details>
<summary><b>Notificações não aparecem</b></summary>

macOS: Ajustes do Sistema → Notificações → Google Chrome (e o app, se aparecer separado).
Windows: Configurações → Sistema → Notificações → Google Chrome.
</details>

## Status

| Plataforma | Estado |
|------------|--------|
| macOS (bash 3.2, sem dependências) | ✅ testado em uso real |
| Windows (PowerShell 5.1+) | beta: escrito em paridade com o Mac, ainda não validado numa máquina Windows. Abra uma issue se algo falhar. |

---

<sub>WhatsApp é marca registrada da Meta Platforms, Inc. Este projeto é independente e não é afiliado, endossado
nem patrocinado pela Meta ou pelo WhatsApp. O ícone do WhatsApp vem do <a href="https://simpleicons.org">Simple Icons</a> (CC0).</sub>

<p align="center"><sub>Feito por <a href="https://adventurelabs.com.br">Adventure Labs</a> · licença <a href="LICENSE">MIT</a></sub></p>
