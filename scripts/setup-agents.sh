#!/bin/bash
set -eu

fail() { printf '%s\n' "$*" >&2; exit 1; }

slug=${AGENT_SKILLS_REPO:-}
if [[ ! "$slug" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9_.-]+$ ||
      "$slug" == */. || "$slug" == */.. || "$slug" == *.git || "$slug" == OWNER/REPO ]]; then
  fail 'Set AGENT_SKILLS_REPO to a trusted GitHub owner/repository (without .git).'
fi
repo="$HOME/repos/src/github.com/$slug"
url="https://github.com/$slug.git"
shared="$HOME/.agents/AGENTS.md"
profile=${1:-}

if (( $# > 1 )) || [[ $# == 1 && "$profile" != /* ]]; then
  fail "Usage: $0 [absolute-path-to-codex-home]"
fi

# Check the extra profile before changing shared instructions.
if [[ -n "$profile" ]]; then
  if [[ ( -e "$profile" || -L "$profile" ) && ! -d "$profile" ]]; then
    fail "Expected a profile directory: $profile"
  fi
  dest="$profile/AGENTS.md"
  if [[ -e "$dest" || -L "$dest" ]]; then
    [[ -L "$dest" && $(readlink "$dest") == "$shared" ]] ||
      fail "Existing profile config, check before retrying: $dest"
  fi
fi

python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' ||
  fail 'Python 3.9 or newer is required.'
if [[ ! -e "$repo" && ! -L "$repo" ]]; then
  git clone --branch main "$url" "$repo"
fi

# Only run the installer from the expected checkout. Leave updates to skills.
cd "$repo"
[[ $(git rev-parse --show-toplevel) == "$(pwd -P)" ]] ||
  fail "Expected a Git repository at $repo"
case "$(git remote get-url origin)" in
  "$url"|"${url%.git}"|"git@github.com:$slug.git"|"git@github.com:$slug") ;;
  *) fail "Unexpected origin in $repo" ;;
esac
changes=$(git status --porcelain --untracked-files=normal)
[[ $(git symbolic-ref --short HEAD) == main && -z "$changes" &&
   $(git rev-parse HEAD) == "$(git rev-parse refs/remotes/origin/main)" ]] ||
  fail "Expected a clean main branch matching origin/main in $repo"

git ls-files --error-unmatch -- scripts/install.sh scripts/doctor.sh >/dev/null
[[ -x scripts/install.sh && -x scripts/doctor.sh ]] ||
  fail 'Expected executable scripts/install.sh and scripts/doctor.sh in the selected repository.'
./scripts/install.sh
./scripts/doctor.sh

if [[ -n "$profile" ]]; then
  [[ -f "$shared" ]] || fail "Missing shared instructions: $shared"
  mkdir -p "$profile"
  if [[ ! -L "$dest" ]]; then
    ln -s "$shared" "$dest"
  fi
  [[ "$dest" -ef "$shared" ]] || fail "Check profile link: $dest"
  printf 'Verified %s\n' "$dest"
fi
