## Start: read it first (Milos, 10.12.2026)

Start is the pinned panel at the top of Milos's TODO tabla. It holds the rules that always apply,
the boundary of what Claude does without asking, the map of where things live and the groups
with their fronts. A Claude chat knows where Start is from Milos's saved preferences and reads it
first. The link is not written here on purpose.
If this file and Start differ, Start wins.

- Group: the group this repository belongs to, as Start lists it (#apps or #affiliate). A message that starts with the group tag alone (or with "stanje") asks for the
  status only: answer from Start, start no work.
- The state of a front lives in its stanje.md and changes in the same commit as the work.
- Milos's own actions go onto the TODO tabla as a card that works without the chat.
- Nothing below 9 from an independent judge goes out. Secrets never go into the repo, a chat or a card.

**Before any change or deploy, read DEPLOY.md.**

## Harness — kada je posao gotov

- **Gotovo = `bash scripts/verify.sh` prolazi** (šta tačno proverava piše u tom fajlu). Ne javljaj „gotovo" i ne push-uj pre toga. Iste provere radi GitHub Actions na svaki push.
- Deploy je samo `git push` na `main`. Ručni deploy (`wrangler deploy`, deploy skripte), force push i rebase su zabranjeni; Claude Code ih blokira hook-om (`.claude/hooks/guard.sh`).
- Svaki popravljen bag dobija test koji bi ga uhvatio. Ako agent ponovi istu grešku, dodaj pravilo u ovaj fajl (kratko, jedan red).
- Harness je isti u svim projektima; šablon i uputstvo: `docs/harness-template/` u repou milossdlc/portfolio-os.

## Portfolio OS (obavezno na početku i na kraju svakog zadatka)

Status svih proizvoda vodi se u Portfolio OS-u (https://os.madeklar.de),
ne u dokumentima. Ovaj repo je proizvod: **MarginScan**.

Claude chat sa Cloudflare konektorom čita i upisuje direktno u D1 bazu `portfolio-os`, bez ključa (tabele products, tasks, notes, log_entries). Funkcija ispod je za alate bez konektora (Codex, skripte).

Pozivi idu preko ove funkcije (ključ: u Claude cloud sesijama ga dodaje mrežna tajna okruženja i agent ga
ne vidi; u drugim alatima je u promenljivoj `PORTFOLIO_OS_KEY`):

```sh
pos() { curl -sS -X POST https://os.madeklar.de/api/agent \
  ${PORTFOLIO_OS_KEY:+-H "Authorization: Bearer $PORTFOLIO_OS_KEY"} -H "content-type: application/json" -d "$1"; }
```

1. Pre rada pročitaj stanje proizvoda (sledeća aktivnost, otvoreni zadaci, spisak beleški):
   `pos '{"action":"product","product":"MarginScan"}'`
   Opšta pravila (marketing, promocija, objava, način rada…) žive u beleškama Portfolio OS-a, ne u repou.
   Iz `notes_index` pročitaj samo one koje se tiču zadatka: `pos '{"action":"note","note":"<naslov>"}'`
   (traženje: `pos '{"action":"notes","query":"marketing"}'`). Uvek važi beleška „Pravila“; način rada je na Startu (vrh ovog fajla).
2. Posle rada upiši jedan red u dnevnik: šta je urađeno, commit, otvoreni nalazi.
   `pos '{"action":"log","product":"MarginScan","text":"…"}'`
3. Ako se promenila faza ili sledeći korak: `update_product` (status, next_action,
   next_action_due); zadatak koji si završio: `update_task` sa `"status":"gotovo"`.

Ključ se nikad ne ispisuje, ne loguje i ne commit-uje. Ako API vrati grešku (nema mreže ili ključa),
na kraju odgovora napiši blok `Portfolio OS: <proizvod> — <šta je urađeno> — sledeće: <…>` da ga Milos prosledi.
Sve akcije: `docs/agent-api.md` u repou milossdlc/portfolio-os.
