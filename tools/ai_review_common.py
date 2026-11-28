"""note 記事を ChatGPT / Google AI にレビューさせる（共通部品 ytkit.review の入口）。

既存の ai_review.ps1（bsk 経由）は残す。こちらは Playwright 経由の共通部品を使う。

usage:
  python tools/ai_review_common.py draft/article.md --slug article
  python tools/ai_review_common.py draft/article.md --slug article --target chatgpt
  python tools/ai_review_common.py draft/article.md --slug article --dry-run
"""
import argparse
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
os.environ.setdefault('PYTHONIOENCODING', 'utf8')

from ytkit.review.__main__ import main


def run():
    ap = argparse.ArgumentParser(add_help=False)
    ap.add_argument('article')
    ap.add_argument('--slug', default=None)
    ap.add_argument('--prompt', default=str(ROOT / 'review' / 'prompt.md'))
    args, rest = ap.parse_known_args()
    slug = args.slug or Path(args.article).stem
    argv = ['custom', str(ROOT / args.article if not Path(args.article).is_absolute() else args.article),
            '--prompt-file', str(ROOT / args.prompt if not Path(args.prompt).is_absolute() else args.prompt),
            '--project', 'noteaffi', '--slug', slug,
            '--out-dir', str(ROOT / 'review')] + rest
    return main(argv)


if __name__ == '__main__':
    raise SystemExit(run())
