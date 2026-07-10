# Seatly — new repo ready locally

The Seatly project was prepared as a **standalone git repo** with 3 branches:

| Branch | Purpose |
|--------|---------|
| `main` | Final tested Flutter code |
| `code-file` | Changeable / WIP code |
| `convApp` | Conversation + product markdown docs |

## Location in this workspace

- Repo folder: `/workspace/seatly-repo`
- Bundle (all branches): `/workspace/seatly-all-branches.bundle`

## Create GitHub repo (your account — agent token cannot create repos)

On your machine (logged into GitHub as `professorbhakta`):

```bash
# Option A — from the prepared folder (copy it down or open in Codespace)
cd seatly-repo
gh repo create professorbhakta/seatly --private --source=. --remote=origin
git push -u origin main
git push -u origin code-file
git push -u origin convApp

# Or run:
./PUSH_TO_GITHUB.sh professorbhakta

# Option B — from bundle
git clone seatly-all-branches.bundle seatly
cd seatly
gh repo create professorbhakta/seatly --private --source=. --remote=origin
git push -u origin --all
```

Working name remains **Seatly** (rename later).
