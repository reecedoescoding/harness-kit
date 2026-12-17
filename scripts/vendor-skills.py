#!/usr/bin/env python3
"""Copy pinned third-party skills into the template (harness-kit).

    python3 scripts/vendor-skills.py             # (re)write template/.agents/skills
    python3 scripts/vendor-skills.py --check     # fail if the copies differ from
                                                 # pinned upstream plus patches
    python3 scripts/vendor-skills.py --upstream REPORT.md
                                                 # list skills that changed
                                                 # upstream since their pin

Sources and pins live in skills/sources.toml; local changes live in
skills/patches/<name>.patch (applied with `git apply`). Skills the kit writes
itself live in skills/local/<name> and use `repo = "kit"`. A skill with
`when = "<copier answer>"` is only copied into projects that answered yes.
Standard library only.
"""

from __future__ import annotations

import argparse
import filecmp
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent
SOURCES = KIT / "skills" / "sources.toml"
PATCHES = KIT / "skills" / "patches"
LOCAL = KIT / "skills" / "local"
DEST = KIT / "template" / "{% if include_skills %}.agents{% endif %}" / "skills"
LICENSE_NAMES = ("LICENSE", "LICENSE.md", "LICENSE.txt")


def load() -> dict:
    with SOURCES.open("rb") as f:
        return tomllib.load(f)


def github_slug(url: str) -> str:
    return url.removeprefix("https://github.com/").removesuffix(".git").strip("/")


def fetch(url: str, ref: str, into: Path) -> Path:
    """Shallow-fetch the repo at commit `ref` into `into`; return it."""
    into.mkdir(parents=True)
    git = ["git", "-C", str(into), "-c", "advice.detachedHead=false"]
    subprocess.run(git + ["init", "-q"], check=True)
    subprocess.run(git + ["fetch", "-q", "--depth", "1", url, ref], check=True)
    subprocess.run(git + ["checkout", "-q", "FETCH_HEAD"], check=True)
    shutil.rmtree(into / ".git")
    return into


def upstream_head(url: str) -> str:
    out = subprocess.run(
        ["git", "ls-remote", url, "HEAD"], check=True, capture_output=True, text=True
    ).stdout
    return out.split()[0]


def build(cfg: dict, out: Path) -> None:
    """Write every pinned skill, its patch, credits and licences into `out`."""
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    with tempfile.TemporaryDirectory() as tmp:
        roots = {}
        for key, repo in cfg["repos"].items():
            roots[key] = fetch(repo["url"], repo["commit"], Path(tmp) / key)
            names = [repo["license_file"]] if "license_file" in repo else LICENSE_NAMES
            lic = next((roots[key] / n for n in names if (roots[key] / n).exists()), None)
            if lic is None:
                sys.exit(f"{key}: no licence file upstream; refusing to copy its skills")
            (out / "LICENSES").mkdir(exist_ok=True)
            shutil.copy(lic, out / "LICENSES" / f"{key}.txt")

        for skill in cfg["skills"]:
            src = LOCAL / skill["name"] if skill["repo"] == "kit" else roots[skill["repo"]] / skill["path"]
            if not (src / "SKILL.md").exists():
                sys.exit(f"{skill['name']}: no SKILL.md at {skill['path']}")
            # Patch in a scratch copy outside any git repo: inside one,
            # `git apply` resolves paths from the repo root and can skip files.
            stage = Path(tmp) / "stage" / skill["name"]
            shutil.copytree(src, stage)
            patch = PATCHES / f"{skill['name']}.patch"
            if patch.exists():
                subprocess.run(["git", "apply", "--verbose", str(patch)], cwd=stage, check=True)
            shutil.copytree(stage, out / dest_name(skill))

    rows, optional = [], []
    for skill in cfg["skills"]:
        if skill["repo"] == "kit":
            source = "harness-kit"
        else:
            repo = cfg["repos"][skill["repo"]]
            patched = " (adapted, see kit patch)" if (PATCHES / f"{skill['name']}.patch").exists() else ""
            source = f"[{github_slug(repo['url'])}]({repo['url']}/tree/{repo['commit'][:12]}/{skill['path']}){patched}"
        (optional if "when" in skill else rows).append(f"| `{skill['name']}` | {skill['why']} | {source} |")
    credits = "\n".join(
        f"- **{github_slug(r['url'])}**: {r['license']}, {r['copyright']}. Full text in `LICENSES/{k}.txt`."
        for k, r in cfg["repos"].items()
    )
    (out / "README.md").write_text(
        "# Skills\n\n"
        "Skills are short playbooks an agent loads when a task needs them. This\n"
        "folder is the one copy every agent reads (Codex, Gemini, Cursor and\n"
        "Antigravity read `.agents/skills/`; Claude Code reads it through the\n"
        "`.claude/skills` link).\n\n"
        "These come from harness-kit, which pins each one to a reviewed upstream\n"
        "version. Do not edit them here: `copier update` replaces this folder.\n"
        "Add a project-only skill in a new folder with a name of its own.\n\n"
        "You don't need to remember names: `start-here` tells the agent which one\n"
        "fits. You can still ask for one by name, for example: \"use the grill-me\n"
        "skill\". Skills marked /name only run when you type that.\n\n"
        "| Skill | What it is for | Source |\n| --- | --- | --- |\n"
        + "\n".join(rows)
        + (
            "\n\nOnly in projects with a web interface (Copier question `web_ui`):\n\n"
            "| Skill | What it is for | Source |\n| --- | --- | --- |\n" + "\n".join(optional)
            if optional else ""
        )
        + "\n\n## Credits\n\n" + credits + "\n"
    )


def dest_name(skill: dict) -> str:
    """Folder name in the template; Copier drops it when the answer is no."""
    if "when" in skill:
        return f"{{% if {skill['when']} %}}{skill['name']}{{% endif %}}"
    return skill["name"]


def same_tree(a: Path, b: Path) -> list[str]:
    diffs = []
    cmp = filecmp.dircmp(a, b)
    diffs += [f"only in kit copy: {n}" for n in cmp.left_only]
    diffs += [f"missing from kit copy: {n}" for n in cmp.right_only]
    for name in cmp.common_files:
        if not filecmp.cmp(a / name, b / name, shallow=False):
            diffs.append(f"differs: {name}")
    for sub in cmp.common_dirs:
        diffs += [f"{sub}/{d}" for d in same_tree(a / sub, b / sub)]
    return diffs


def upstream_report(cfg: dict) -> str:
    lines = ["# Upstream skill changes", ""]
    changed = 0
    with tempfile.TemporaryDirectory() as tmp:
        for key, repo in cfg["repos"].items():
            head = upstream_head(repo["url"])
            if head == repo["commit"]:
                continue
            old = fetch(repo["url"], repo["commit"], Path(tmp) / f"{key}-old")
            new = fetch(repo["url"], head, Path(tmp) / f"{key}-new")
            for skill in (s for s in cfg["skills"] if s["repo"] == key):
                a, b = old / skill["path"], new / skill["path"]
                if not b.exists():
                    lines.append(f"- `{skill['name']}`: **removed or moved upstream**")
                    changed += 1
                    continue
                if same_tree(a, b):
                    changed += 1
                    compare = f"{repo['url']}/compare/{repo['commit'][:12]}...{head[:12]}"
                    lines.append(f"- `{skill['name']}` changed upstream ([compare]({compare}))")
            lines.append(f"\n{github_slug(repo['url'])}: pinned `{repo['commit'][:12]}`, upstream `{head[:12]}`\n")
    if not changed:
        return "No pinned skill has changed upstream.\n"
    lines += [
        "",
        "Nothing has been changed in the kit. To take an update: read the diff,",
        "bump the commit in `skills/sources.toml`, run `python3 scripts/vendor-skills.py`,",
        "and open a PR.",
    ]
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--upstream", metavar="REPORT")
    args = ap.parse_args()
    cfg = load()

    if args.upstream:
        report = upstream_report(cfg)
        Path(args.upstream).write_text(report)
        print(report)
    elif args.check:
        with tempfile.TemporaryDirectory() as tmp:
            fresh = Path(tmp) / "skills"
            build(cfg, fresh)
            diffs = same_tree(DEST, fresh)
        if diffs:
            print("Vendored skills do not match their pinned sources and patches:")
            print("\n".join(f"  {d}" for d in diffs))
            print("Run: python3 scripts/vendor-skills.py")
            sys.exit(1)
        print(f"{len(cfg['skills'])} vendored skills match their pins.")
    else:
        build(cfg, DEST)
        print(f"Wrote {len(cfg['skills'])} skills to {DEST.relative_to(KIT)}")


if __name__ == "__main__":
    main()
