#!/data/data/com.termux/files/usr/bin/bash
# Flash snuker: objavi na GitHub Pages (pokreni: bash deploy.sh)
set -e
cd "$(dirname "$0")"
REPO=flash-snuker
command -v git >/dev/null 2>&1 || pkg install -y git
command -v gh  >/dev/null 2>&1 || pkg install -y gh
if ! gh auth status >/dev/null 2>&1; then
  echo ">> Prijava na GitHub. Prati upute: otvori github.com/login/device i upiši kod."
  gh auth login -h github.com -p https -w
fi
gh auth setup-git
GHUSER=$(gh api user -q .login)
GHID=$(gh api user -q .id)
git config --global user.name "$GHUSER"
git config --global user.email "$GHID+$GHUSER@users.noreply.github.com"
[ -d .git ] || git init -q -b main
git branch -M main
git add -A
git commit -q -m "Flash snuker" || echo "(nema novih promjena)"
if ! gh repo view "$GHUSER/$REPO" >/dev/null 2>&1; then
  gh repo create "$REPO" --public --description "Flash d.o.o. Gorazde - snuker"
fi
git remote remove origin >/dev/null 2>&1 || true
git remote add origin "https://github.com/$GHUSER/$REPO.git"
git push -u origin main
gh api -X POST "repos/$GHUSER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 || true
echo
echo "================================================"
echo " GOTOVO. Tvoj GitHub username: $GHUSER"
echo " Link za igru (radi za 1-2 min):"
echo " https://$GHUSER.github.io/$REPO/"
echo "================================================"
