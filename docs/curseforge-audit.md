# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1885182): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/Integrations; Source → Source Code: GitHub, https://github.com/MatthewSokol/Integrations; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/Integrations; source host GitHub, https://github.com/MatthewSokol/Integrations, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-21: description and gallery (project 1885182)

- **Plan:** approval page "Integrations CurseForge update" (https://claude.ai/artifact/7HBoKD4wHwyURLE3jRSTk3), rows 1.1-1.4. 1.1 logo: no change needed (the live logo already is `docs/icon.png`). 1.2 replace the description with the README (`docs/curseforge-backup/2026-12-20/description-new.md`). 1.3 upload `docs/screenshots/overview.png`, featured, title "Every bridge you have, and whether both its addons are on.", no description. 1.4 upload `docs/screenshots/recommended.png` second, title "Bridges for addons you already have, and pairings worth a look.", no description.
- **Approved:** rows 1.2, 1.3 and 1.4 ticked and "Proceed with UI driven update" clicked 2026-12-21 01:55 UTC (each hash matched its row). An earlier Proceed click saved nothing because no row was ticked; the page now says so.
- **Backup:** `docs/curseforge-backup/2026-12-20/`: `description-before.md` and `logo-before.png` (read 2026-12-20 19:06 UTC; the description was compared again right before the change and was unchanged), `gallery-before.txt` (empty gallery).
- **Done (2026-12-21, by 02:00 UTC):** project id and sign-in checked first. 1.2: editor content replaced, saved ("Changes saved successfully"), reloaded; same words and links as the approved text, with CurseForge's reformatting (`*` list markers, a padded table with `<code>` tags, the trailing space after `Integration:` in a code span trimmed). 1.3 and 1.4: both uploaded ("Images uploaded successfully"), titles set and descriptions cleared ("Edit successful"), read back after a reload: overview first and featured, recommended second. The featured star was set by a click that landed on it while the page loaded; it matches the plan.
- **Not done:** nothing.
- **Validation:** pending: "Integrations CurseForge check" (https://claude.ai/artifact/YBqspMg1QTAbmKPPBqurLh), rows 1.2.a, 1.3.a and 1.4.a pre-ticked (proved on the author site); 1.2.b and 1.3.b wait for the live page, which at 02:00 UTC still showed the old description (CurseForge caches public pages).
