#!/usr/bin/env python3
"""記事の「型」と価格確認日のレポート、楽天リンクと記事の対応表を作る。

正本: docs/IMPLEMENTATION_MAP.md
入力は data/articles.md（台帳）と data/bodies/*.html（公開本文の控え）だけ。**記事本文は書き換えない。**

出力（既定）:
  data/article_type_report.md  記事ごとの型の充足・見出し構成・価格と情報源の確認日
  data/affiliate_links.md      楽天アフィリエイトリンクと記事の対応表（記事別に成果を追うための台帳）

使い方:
  python3 tools/article_report.py
  python3 tools/article_report.py --bodies DIR --registry FILE --out-dir DIR
  python3 tools/article_report.py --print          # 生成物を標準出力にも出す

終了コード: 0 生成できた / 1 入力不備（控えが無い・pc= の無いアフィリエイトリンク）/ 2 台帳が無い
"""
import html as html_mod
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from urllib.parse import parse_qs, urlparse

import article_registry

ROOT = Path(__file__).resolve().parents[1]
BODIES = ROOT / 'data' / 'bodies'
OUT = ROOT / 'data'

AFF_PREFIX = 'https://hb.afl.rakuten.co.jp/'
H2_RE = re.compile(r'<h2[^>]*>(.*?)</h2>', re.S)
TABLE_RE = re.compile(r'<table\b', re.I)
TAG_RE = re.compile(r'<[^>]+>')
A_TAG_RE = re.compile(r'<a\b([^>]*)>(.*?)</a>', re.S)
HREF_RE = re.compile(r'href="([^"]+)"')
ALT_RE = re.compile(r'\balt="([^"]*)"', re.I)
PR_RE = re.compile(r'[（(]PR[）)]')
LINK_ID_RE = re.compile(r'/ichiba/([0-9a-f]+\.[0-9a-f]+\.[0-9a-f]+\.[0-9a-f]+)/')
DATE_RE = re.compile(r'(\d{4})年(\d{1,2})月(\d{1,2})日(?:\s*[／/]\s*(\d{1,2})日)?時点')
SRC_DATE_RE = re.compile(r'情報源（確認日：([^）]+)）')

# 型の判定項目。値は判定関数（このレポートの基準はセクション6に書く）。
TYPE_ITEMS = ('結論', '想定読者', '比較表', 'よくある質問', 'まとめ', '情報源', '確認日', '関連リンク')


def clean(s: str) -> str:
    return ' '.join(html_mod.unescape(TAG_RE.sub('', s)).split())


def cell(s: str) -> str:
    """Markdown の表セル用（| と改行を潰す）。"""
    return clean(s).replace('|', '\\|')


def short(s: str, n: int = 26) -> str:
    s = clean(s)
    return s if len(s) <= n else s[:n] + '…'


@dataclass
class Link:
    href: str
    label: str
    section: str
    url: str = ''
    shop: str = ''
    item_id: str = ''
    link_id: str = ''


@dataclass
class Article:
    title: str
    key: str
    api_id: str
    url: str
    text: str = ''
    h2: list[str] = field(default_factory=list)
    tables: int = 0
    pr: int = 0
    cautions: int = 0
    related: int = 0
    price_dates: list[tuple[int, int, int]] = field(default_factory=list)
    src_date: str | None = None
    links: list[Link] = field(default_factory=list)


def price_dates(text: str) -> list[tuple[int, int, int]]:
    """本文中の「YYYY年M月D日時点」。'11月27日／28日時点' は2日ぶんとして扱う。"""
    seen: list[tuple[int, int, int]] = []
    for m in DATE_RE.finditer(text):
        y, mo, d = int(m.group(1)), int(m.group(2)), int(m.group(3))
        for day in (d, int(m.group(4)) if m.group(4) else None):
            if day and (y, mo, day) not in seen:
                seen.append((y, mo, day))
    return seen


def locate(href: str) -> dict[str, str]:
    """アフィリエイトURLから、リンク先の商品URL・ショップ・商品ID・リンクIDを取り出す。"""
    url = parse_qs(urlparse(href).query).get('pc', [''])[0]
    parts = [p for p in urlparse(url).path.split('/') if p] if url else []
    m = LINK_ID_RE.search(href)
    return {
        'url': url,
        'shop': parts[0] if parts else '',
        'item_id': parts[1] if len(parts) > 1 else '',
        'link_id': m.group(1) if m else '',
    }


def extract_links(html: str) -> list[Link]:
    heads = [(m.start(), clean(m.group(1))) for m in H2_RE.finditer(html)]
    out: list[Link] = []
    for m in A_TAG_RE.finditer(html):
        hm = HREF_RE.search(m.group(1))
        if not hm:
            continue
        href = html_mod.unescape(hm.group(1))
        if not href.startswith(AFF_PREFIX):
            continue
        label = clean(m.group(2))
        if not label:
            am = ALT_RE.search(m.group(1))
            label = html_mod.unescape(am.group(1)) if am else '(表記なし)'
        section = next((t for s, t in reversed(heads) if s < m.start()), '(見出し前)')
        out.append(Link(href=href, label=label, section=section, **locate(href)))
    return out


def load(bodies: Path, registry: Path | None) -> tuple[list[Article], list[str]]:
    errors: list[str] = []
    arts: list[Article] = []
    for title, key, api_id, url in article_registry.rows(registry):
        f = bodies / f'{key}.html'
        if not f.exists():
            errors.append(f'台帳にあるのに本文の控えが無い: {key}（{f}）')
            continue
        html = f.read_text(encoding='utf-8')
        a = Article(title, key, api_id, url)
        a.text = clean(html)
        a.h2 = [clean(m.group(1)) for m in H2_RE.finditer(html)]
        a.tables = len(TABLE_RE.findall(html))
        a.pr = len(PR_RE.findall(a.text))
        a.cautions = a.text.count('注意点')
        a.related = a.text.count('関連：')
        a.price_dates = price_dates(a.text)
        m = SRC_DATE_RE.search(a.text)
        a.src_date = m.group(1) if m else None
        a.links = extract_links(html)
        for l in a.links:
            if not l.url:
                errors.append(f'pc= が無いアフィリエイトリンク: {key} / {l.label[:30]} / {l.href[:60]}')
        arts.append(a)
    return arts, errors


def checks(a: Article) -> dict[str, bool]:
    h2 = ''.join(a.h2)
    return {
        '結論': ('結論' in h2) or ('迷ったら' in a.text),
        '想定読者': any(k in h2 for k in ('想定読者', '読んでほしい', '対象')),
        '比較表': any('比較表' in h or '横で比べる' in h or '要約' in h for h in a.h2),
        'よくある質問': 'よくある質問' in h2,
        'まとめ': 'まとめ' in h2,
        '情報源': '情報源' in h2,
        '確認日': bool(a.src_date),
        '関連リンク': a.related > 0,
    }


def fmt_dates(ds: list[tuple[int, int, int]]) -> str:
    if not ds:
        return 'なし'
    years = {y for y, _, _ in ds}
    label = '・'.join(f'{mo}/{d}' for y, mo, d in ds)
    return label if len(years) == 1 and years.pop() == 2026 else '・'.join(f'{y}/{mo}/{d}' for y, mo, d in ds)


def dates_full(ds: list[tuple[int, int, int]]) -> set[str]:
    return {f'{y}年{mo}月{d}日' for y, mo, d in ds}


def mark(b: bool) -> str:
    return '○' if b else '×'


def render_type_report(arts: list[Article]) -> str:
    n = len(arts)
    chks = {a.key: checks(a) for a in arts}
    total = {k: sum(1 for c in chks.values() if c[k]) for k in TYPE_ITEMS}
    outlined = sum(1 for a in arts if a.tables)
    with_cmp = [a for a in arts if chks[a.key]['比較表']]
    piped = sum(1 for a in with_cmp if '｜' in a.text)
    lengths = sorted(len(a.text) for a in arts)
    date_counts: dict[str, int] = {}
    date_first: dict[str, tuple[int, int, int]] = {}
    for a in arts:
        label = fmt_dates(a.price_dates)
        date_counts[label] = date_counts.get(label, 0) + 1
        first = min(a.price_dates) if a.price_dates else (9999, 99, 99)
        date_first[label] = min(date_first.get(label, first), first)

    L: list[str] = []
    L.append('# 記事の型と価格確認日')
    L.append('')
    L.append('> 生成物。`python3 tools/article_report.py` が `data/articles.md` と `data/bodies/*.html` から作る。')
    L.append('> **手で編集しない**（再実行で上書きされる）。このレポートは記事を書き換えるためのものではない。')
    L.append('')
    L.append(f'対象: 台帳の {n} 本（`data/bodies/` の公開本文の控え）。文字数はタグを除いた本文の長さ。')
    L.append('')
    L.append('## 1. 集計')
    L.append('')
    L.append('| 項目 | あり | なし |')
    L.append('|---|---|---|')
    for k in TYPE_ITEMS:
        L.append(f'| {k} | {total[k]} | {n - total[k]} |')
    L.append('')
    L.append('## 2. 読み取れること')
    L.append('')
    L.append(f'- **冒頭の結論が無い。** 「結論」の見出しか「迷ったら」の一文があるのは {total["結論"]}/{n} 本。')
    L.append(f'- **比較表が表になっていない。** 「比較表」系の見出しは {len(with_cmp)}/{n} 本にあるが、'
             f'`<table>` を使っているのは {outlined}/{n} 本。うち「｜」で区切ったテキストが {piped} 本、'
             f'残り {len(with_cmp) - piped} 本は表組みでも「｜」区切りでもなく、文章の中で項目を並べている。'
             'どちらも横に並べて比べる形にはなっていない。')
    ordered_dates = sorted(date_counts, key=lambda k: date_first[k])
    L.append('- **価格の確認日が揃っていない。** ' + '、'.join(f'{k} が {date_counts[k]}本' for k in ordered_dates) + '。'
             '同じ記事の中で2日が混在しているものもある。')
    L.append(f'- **情報源の確認日が入っていない記事がある。** 「情報源」の見出しは {total["情報源"]}/{n} 本にあるが、'
             f'「（確認日：…）」まで書いているのは {total["確認日"]}/{n} 本。')
    L.append(f'- **記事間リンクはほぼ全域にある。** 「関連：」の一文があるのは {total["関連リンク"]}/{n} 本。')
    L.append(f'- 長さは {lengths[0]:,}〜{lengths[-1]:,} 文字（中央値 {lengths[len(lengths) // 2]:,} 文字）。')
    low = [a for a in arts if sum(chks[a.key].values()) < 6]
    L.append('- **型の充足が6/8未満の記事**: ' + (
                 '、'.join(f'{cell(short(a.title, 20))}（{sum(chks[a.key].values())}/8・{len(a.text):,}文字）' for a in low)
                 if low else 'なし') + '。見直しの候補（再公開は人の判断）。')
    L.append('')
    L.append('## 3. 記事一覧')
    L.append('')
    L.append('| # | 記事 | 文字数 | 結論 | 想定読者 | 比較表 | 表組み | FAQ | まとめ | 情報源 | 確認日 | 関連 | 充足 |')
    L.append('|---|---|---:|---|---|---|---|---|---|---|---|---|---|')
    for i, a in enumerate(arts, 1):
        c = chks[a.key]
        ok = sum(1 for k in TYPE_ITEMS if c[k])
        flags = [c['結論'], c['想定読者'], c['比較表'], bool(a.tables),
                 c['よくある質問'], c['まとめ'], c['情報源'], c['確認日'], c['関連リンク']]
        L.append(f'| {i} | {cell(short(a.title))} | {len(a.text):,} | ' +
                 ' | '.join(mark(f) for f in flags) + f' | {ok}/{len(TYPE_ITEMS)} |')
    L.append('')
    L.append('## 4. 価格と情報源の確認日')
    L.append('')
    L.append('| # | 記事 | 価格の確認日 | 情報源の確認日 | 一致 |')
    L.append('|---|---|---|---|---|')
    for i, a in enumerate(arts, 1):
        if not a.src_date:
            verdict = '—'
        elif dates_full(a.price_dates) == {a.src_date}:
            verdict = '一致'
        else:
            verdict = '不一致'
        L.append(f'| {i} | {cell(short(a.title))} | {fmt_dates(a.price_dates)} | {a.src_date or "なし"} | {verdict} |')
    L.append('')
    L.append('## 5. 記事ごとの構成')
    L.append('')
    for i, a in enumerate(arts, 1):
        c = chks[a.key]
        missing = [k for k in TYPE_ITEMS if not c[k]]
        L.append(f'### {i}. {a.title}')
        L.append('')
        L.append(f'- キー `{a.key}` / 文字数 {len(a.text):,} / 注意点 {a.cautions}箇所 / （PR）{a.pr}箇所 / '
                 f'楽天リンク {len(a.links)}本（ユニーク {len({l.href for l in a.links})}本）')
        L.append(f'- 見出し: {" → ".join(a.h2) if a.h2 else "なし"}')
        L.append(f'- 型: {len(TYPE_ITEMS) - len(missing)}/{len(TYPE_ITEMS)}'
                 + (f'（欠け: {"、".join(missing)}）' if missing else '（全部あり）'))
        L.append(f'- 価格の確認日: {fmt_dates(a.price_dates)} ／ 情報源の確認日: {a.src_date or "なし"}')
        L.append('')
    L.append('## 6. 型の基準（このレポートの判定方法）')
    L.append('')
    L.append('下の8項目を「型」としている。今の13本で多数派の形と、実装マップの決定（価格の表記・情報源の書式）から作った。')
    L.append('**新規記事は8項目すべてをそろえる。既存13本はこのレポートで状態を見るだけで、書き換えない**（再公開は人の判断）。')
    L.append('')
    L.append('| 項目 | 判定方法 | 標準の書き方 |')
    L.append('|---|---|---|')
    L.append('| 結論 | 見出しに「結論」がある、または本文に「迷ったら」がある | 冒頭の3段落以内に、用途別の第一候補を箇条書きで置く |')
    L.append('| 想定読者 | 見出しに「想定読者」「読んでほしい」「対象」がある | 誰に向けた記事かを最初の見出しで言い切る |')
    L.append('| 比較表 | 見出しに「比較表」「横で比べる」「要約」がある | `<table>` で、価格・主要スペック・向いている人を横に並べる |')
    L.append('| よくある質問 | 見出しに「よくある質問」がある | 4問程度。価格の時点と「使用感ではない」ことを必ず入れる |')
    L.append('| まとめ | 見出しに「まとめ」がある | 用途別の結論を1行ずつ繰り返す |')
    L.append('| 情報源 | 見出しに「情報源」がある | 製品ごとに「製品名：メーカー公式 URL ／ 楽天の商品ページ URL」 |')
    L.append('| 確認日 | 「情報源（確認日：YYYY年M月D日）」の形がある | 価格の確認日と同じ日にする |')
    L.append('| 関連リンク | 本文に「関連：」の一文がある | 末尾に1文。相互リンクの相手を決めてから書く |')
    L.append('')
    return '\n'.join(L)


def render_link_map(arts: list[Article]) -> str:
    occ = sum(len(a.links) for a in arts)
    by_url: dict[str, set[str]] = {}
    by_id: dict[str, set[str]] = {}
    for a in arts:
        for l in a.links:
            by_url.setdefault(l.url or l.href, set()).add(a.key)
            if l.link_id:
                by_id.setdefault(l.link_id, set()).add(a.key)
    shared_urls = {u: ks for u, ks in by_url.items() if len(ks) > 1}
    shared_ids = {i: ks for i, ks in by_id.items() if len(ks) > 1}

    L: list[str] = []
    L.append('# 楽天リンクと記事の対応表')
    L.append('')
    L.append('> 生成物。`python3 tools/article_report.py` が `data/bodies/*.html` から作る。**手で編集しない**。')
    L.append('> 目的は、楽天の成果（注文明細の商品名）から「どの記事のリンクか」を逆引きすること。')
    L.append('')
    L.append('## 1. 集計')
    L.append('')
    L.append(f'- 記事 {len(arts)} 本 / リンク {occ} 箇所 / ユニークな商品URL {len(by_url)} 本')
    L.append(f'- リンクID（URL の `/ichiba/` に続く4区切り）は {len(by_id)} 種。'
             f'そのうち **{len(shared_ids)} 種が複数記事で共用**されていて、リンクIDから記事は決まらない。')
    L.append(f'- 同じ商品URLを2記事以上で使っているもの: {len(shared_urls)} 本（記事別の成果を分けられない）')
    L.append('')
    L.append('## 2. 記事別のリンク数')
    L.append('')
    L.append('| # | 記事 | リンク数 | ユニーク | 他記事と共用 |')
    L.append('|---|---|---:|---:|---:|')
    for i, a in enumerate(arts, 1):
        uniq = {l.url or l.href for l in a.links}
        shared = sum(1 for u in uniq if len(by_url.get(u, ())) > 1)
        L.append(f'| {i} | {cell(short(a.title))} | {len(a.links)} | {len(uniq)} | {shared} |')
    L.append('')
    L.append('## 3. 対応表（記事別）')
    L.append('')
    for i, a in enumerate(arts, 1):
        L.append(f'### {i}. {a.title}')
        L.append('')
        L.append(f'`{a.key}` / {a.url}')
        L.append('')
        if not a.links:
            L.append('（楽天アフィリエイトリンクなし）')
            L.append('')
            continue
        L.append('| # | 商品（アンカー表記） | ショップ | 商品URL | リンクID | 記事内の見出し |')
        L.append('|---|---|---|---|---|---|')
        for j, l in enumerate(a.links, 1):
            L.append(f'| {j} | {cell(short(l.label, 40))} | {cell(l.shop)} | {cell(l.url or "（pc= なし）")} | '
                     f'`{l.link_id or "-"}` | {cell(short(l.section, 18))} |')
        L.append('')
    L.append('## 4. 記事別に成果を見るために')
    L.append('')
    L.append('楽天アフィリエイトのレポートは「期間別・ショップ別・注文明細（＋成果報酬）」の4種類で、**記事やリンク単位の成果は出ない**。'
             '記事別に切るには、リンク作成時に **計測ID** を付けておき、注文明細を計測IDで絞り込む（[レポートの説明](https://affiliate.rakuten.co.jp/guides/report)、'
             '[計測IDの使い方](https://note.com/rakutenaffiliate/n/n3cf77e5d3fee)）。')
    L.append('')
    L.append('- このリポジトリの既存リンクには計測IDが付いていない（URLのパラメータは `pc` / `link_type` / `ut` だけ）。'
             'そのため今できるのは「注文明細の商品名 → この対応表 → 記事」の逆引きだけ。')
    L.append(f'- 同じ商品を複数記事で紹介している {len(shared_urls)} 本は、注文明細からはどちらの記事か分からない（按分できない）。')
    L.append('- 計測IDは**系統ごと**に付ける（8個）。系統の中で2本を比べたいときだけ、その記事に記事IDを1個足す。'
             '割り当ては `data/measurement_ids.md`、理由は `docs/ADR/0003-measurement-ids.md`。')
    L.append('- 計測IDで分かるのは**注文（売上）だけ**で、クリック数は計測ID別に出ない（期間別・ショップ別の粒度）。'
             '注文明細は6ヶ月まで。')
    L.append('- 計測IDを付けるには、その記事のリンクを作り直して再公開する必要がある。'
             '既存13本は価格チェックで再公開する記事から順に差し替える。')
    L.append('- 上限は20個とされている（公式ページに明記が見つからないので実機で確認する）。'
             '系統8個なので、比較用に12個を残せる。')
    L.append('')
    L.append('## 5. 参考')
    L.append('')
    L.append('- アフィリエイトレポートの種類: https://affiliate.rakuten.co.jp/guides/report')
    L.append('- 計測ID（記事別の成果を分ける仕組み）: https://note.com/rakutenaffiliate/n/n3cf77e5d3fee')
    L.append('- リンクタイプ別の見方（商品リンク／ショップリンク等）: https://affiliate.faq.rakuten.net/detail/000009972')
    L.append('')
    return '\n'.join(L)


def main() -> int:
    args = sys.argv[1:]
    bodies, registry, out_dir = BODIES, None, OUT
    show = '--print' in args
    i = 0
    while i < len(args):
        a = args[i]
        if a in ('--bodies', '--registry', '--out-dir'):
            if i + 1 >= len(args):
                print(f'{a} に値が無い', file=sys.stderr)
                return 2
            val = args[i + 1]
            if a == '--bodies':
                bodies = Path(val)
            elif a == '--registry':
                registry = Path(val)
            else:
                out_dir = Path(val)
            i += 2
            continue
        if a != '--print':
            print(f'知らない引数: {a}', file=sys.stderr)
            return 2
        i += 1

    if not bodies.is_dir():
        print(f'本文の控えが無い: {bodies}', file=sys.stderr)
        return 1
    if registry is not None and not registry.exists():
        print(f'台帳が無い: {registry}', file=sys.stderr)
        return 2

    arts, errors = load(bodies, registry)
    if not arts:
        print('台帳に記事が無い、または控えが1本も無い', file=sys.stderr)
        return 2

    for e in errors:
        print(f'FAIL {e}', file=sys.stderr)

    out_dir.mkdir(parents=True, exist_ok=True)
    report = render_type_report(arts)
    links = render_link_map(arts)
    (out_dir / 'article_type_report.md').write_text(report + '\n', encoding='utf-8')
    (out_dir / 'affiliate_links.md').write_text(links + '\n', encoding='utf-8')
    if show:
        print(report)
        print()
        print(links)

    occ = sum(len(a.links) for a in arts)
    print(f'article_report: {len(arts)} articles / {occ} affiliate links')
    print(f'  wrote {out_dir / "article_type_report.md"}')
    print(f'  wrote {out_dir / "affiliate_links.md"}')
    if errors:
        print(f'  {len(errors)} error(s)')
        return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
