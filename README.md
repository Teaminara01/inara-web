# Inara AI — Website

Marketing website for **Inara AI** (Build. Grow. Automate.). Next.js 16 (App Router, Cache Components), React 19, Tailwind CSS v4, TypeScript.

- **No backend:** the site is fully static. Lead forms open a pre-filled WhatsApp chat.
- **File-based content:** all copy and business data live in typed files under `content/`.

## Getting started

```bash
npm install
cp .env.example .env.local   # set NEXT_PUBLIC_SITE_URL
npm run dev                  # http://localhost:3000
```

| Script              | What it does                               |
| ------------------- | ------------------------------------------ |
| `npm run dev`       | Dev server (Turbopack)                     |
| `npm run typecheck` | Generates route types, then `tsc --noEmit` |
| `npm run lint`      | ESLint (Next core-web-vitals + TypeScript) |
| `npm run build`     | Production build (prerenders every page)   |

Before you push, run `npm run lint && npm run typecheck && npm run build`.

## Changing content

Edit files in `content/`. Your editor autocompletes fields and flags mistakes as you type.

| To change…                          | Edit                                                   |
| ----------------------------------- | ------------------------------------------------------ |
| Phone, email, WhatsApp number       | `content/site.ts` → `contact`                          |
| Menu, footer links, button labels   | `content/site.ts` → `nav`, `footer`, `ui`              |
| Home page sections and their order  | `content/home.ts`                                      |
| A service page                      | `content/services/<practice>/<service>.ts`             |
| CTA labels (everywhere)             | `content/ctas.ts`                                      |
| Contact form fields / WhatsApp text | `content/forms/contact.ts`                             |
| Track-record numbers                | `content/stats.ts` (keep `enabled: false` until real)  |

**To add a service:** copy a sibling file in `content/services/<practice>/`, then add it to that practice's `services` array in `content/services/index.ts`. The page, sitemap entry, menus, and form option appear automatically.

## Deploy (Docker + Traefik)

The VPS runs Traefik on the external `setups_proxy` network, with the `websecure` entrypoint and the `myresolver` certresolver. `docker-compose.yml` builds a standalone Next.js image and attaches Traefik labels. It publishes no host ports.

**One-time setup on the VPS (as `deployer`):**

```bash
# 1. Add a read-only GitHub deploy key for this repo, then clone it
git clone git@github.com:Teaminara01/inara-web.git ~/apps/inara-web

# 2. Create the deploy env file (DOMAIN = hostname Traefik routes to the site)
mkdir -p /home/deployer/apps/environment/inara-web
echo "DOMAIN=inara.187.127.189.58.nip.io" > /home/deployer/apps/environment/inara-web/deploy_dev.env
```

**Each deploy** (`scripts/inara-web.sh` pulls the branch, rebuilds, restarts):

```bash
~/apps/inara-web/scripts/inara-web.sh                      # develop + deploy_dev.env
~/apps/inara-web/scripts/inara-web.sh -b main -e /home/deployer/apps/environment/inara-web/deploy_prod.env
~/apps/inara-web/scripts/inara-web.sh -h                   # all flags (-b branch, -e env, -f compose file, -d repo dir)

# optional shortcut next to your other app scripts
ln -s ~/apps/inara-web/scripts/inara-web.sh ~/apps/inara-web.sh
```

`NEXT_PUBLIC_SITE_URL` is baked in at build time as `https://$DOMAIN`, so changing `DOMAIN` requires a rebuild. The deploy script always rebuilds.

## Project docs

Read `CLAUDE.md` and the guides in `.claude/`:

- `PROJECT.md`: business context and open items
- `CONTENT.md`: content system
- `BACKEND.md`: WhatsApp forms
- `STYLE_GUIDE.md`: brand
- `CONTEXT-NEXT-JS-FE.md`: frontend conventions

Original brand material is in `content-info/` (reference only).
