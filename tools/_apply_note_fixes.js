const fs = require('fs');

const capture = JSON.parse(fs.readFileSync('tools/_draft_capture.json', 'utf8'));
const req = capture.requests.find(r =>
  r.method === 'POST' && String(r.url).includes('/api/v1/text_notes/draft_save'));
if (!req) throw new Error('draft_save request not found in capture');
const raw = JSON.parse(req.request_body.text);
let body = raw.body;
const log = [];
function count(s) { return body.split(s).length - 1; }
function must(from, to, label) {
  const n = count(from);
  if (n !== 1) throw new Error(`${label}: expected 1 occurrence, found ${n} (${from.slice(0, 40)})`);
  body = body.replace(from, to);
  log.push(`${label}: 1 -> 1`);
}
function optional(from, to, label) {
  const n = count(from);
  body = body.split(from).join(to);
  log.push(`${label}: ${n} occurrence(s) handled`);
}
function replaceWithFallback(candidates, to, label) {
  const found = candidates.find(s => count(s) === 1);
  if (!found) throw new Error(`${label}: none of ${candidates.length} candidate(s) found exactly once`);
  body = body.replace(found, to);
  log.push(`${label}: matched "${found.slice(0, 32)}"`);
}

must('誰向けの記事か', 'この記事の想定読者', 'readers heading');
replaceWithFallback([
  '選び方のポイントは3つです。',
  '見るべき点は、指向性、サンプリングレートとビット深度、接続と給電です。'
], '比べる点は、指向性、サンプリングレートとビット深度、接続と給電です。', 'criteria lead');
must('結論：用途別のおすすめ', '用途別のおすすめ5選', 'recommendations heading');
must(
  '価格を抑えつつ24bitに対応したいなら：Logicool G Blue Yeti Nano。24bit/48kHzに対応します。比較は掲載した5製品の範囲です。',
  '価格を重視するなら：Logicool G Blue Yeti Nano。掲載価格では5製品中最安で、24bit/48kHzにも対応しています。',
  'nano recommendation');
must(
  '5製品の中で最も価格を抑えつつ24bit録音に対応したい人。',
  '掲載価格では5製品中最安の24bit/48kHz対応品を探している人。',
  'nano target reader');
optional('比較は掲載した5製品の範囲です。', '', 'duplicate scope note');
must(
  'XLR接続も視野に入れるなら：Shure MV7+。USB-CとXLRの両方を備えます。',
  'XLR接続も視野に入れるなら：Shure MV7+。@@XLRNEW@@USB-CとXLRの両方を備えます。',
  'mv7 recommendation (protected insert)');
must(
  'XLRで使う場合：XLR対応はMV7+だけです。',
  'XLRで使う場合：@@XLRNEW2@@',
  'XLR usage note (protected insert)');
optional(
  'XLR対応はMV7+だけです。',
  'XLR対応は、掲載5製品の中ではMV7+だけです。',
  'remaining XLR-only mention');
must('@@XLRNEW2@@', '掲載5製品の中ではXLR対応はMV7+だけです。', 'restore usage-note insert');
must('@@XLRNEW@@', '掲載5製品の中ではXLR対応はMV7+だけです。', 'restore recommendation insert');
must(
  '外形寸法は公式PDFが図版のため未確認です。',
  '外形寸法は日本語ユーザーガイド14ページに169.5mm／90mm／164.0mm（ヨーク含む高さ）と記載されています。',
  'dimensions');
must(
  '3.5mmヘッドホン出力の有無は、確認した情報に記載がありません。',
  '公式仕様ページのHeadphone Amplifier欄にはヘッドホンアンプ出力（インピーダンス>16Ω、RMS出力130mW）が記載されていますが、端子径の記載はありません。',
  'headphone output');
must('購入前に確認すること', '買う前に確かめたいこと', 'checklist heading');

// Move the comparison-table <ul> directly below the "比較表" heading.
const uls = [...body.matchAll(/<ul\b[^>]*>[\s\S]*?<\/ul>/g)].filter(m => m[0].includes('製品名 ・・価格'));
if (uls.length !== 1) throw new Error(`comparison table ul: expected 1, found ${uls.length}`);
const ul = uls[0][0];
body = body.slice(0, uls[0].index) + body.slice(uls[0].index + ul.length);
const headings = [...body.matchAll(/<h2\b[^>]*>比較表<\/h2>/g)];
if (headings.length !== 1) throw new Error(`比較表 heading: expected 1, found ${headings.length}`);
const h = headings[0];
const at = h.index + h[0].length;
body = body.slice(0, at) + ul + body.slice(at);
log.push(`comparison table ul moved (${ul.length} chars) after 比較表 heading`);
const leadingEmptyUl = body.match(/^<ul\b[^>]*>[\s\S]*?<\/ul>/);
if (leadingEmptyUl && !leadingEmptyUl[0].replace(/<[^>]*>/g, '').trim()) {
  body = body.slice(leadingEmptyUl[0].length);
  log.push('leading empty ul removed');
}

const next = { ...raw, body, body_length: body.length };
fs.writeFileSync('tools/_draft_save_new.json', JSON.stringify(next), 'utf8');
const checks = {
  body_length: body.length,
  old_length: raw.body.length,
  anchors: (body.match(/<a\b/g) || []).length,
  figure_img: (body.match(/<figure\b[^>]*>[\s\S]*?<img\b/g) || []).length,
  pr: (body.match(/（PR）/g) || []).length,
  ul_after_heading: body.indexOf(ul) === body.indexOf('>比較表</h2>') + '>比較表</h2>'.length,
  old_phrases: [
    '誰向けの記事か', '選び方のポイントは3つです。', '見るべき点は、指向性',
    '結論：用途別のおすすめ', '比較は掲載した5製品の範囲です。',
    '外形寸法は公式PDFが図版のため未確認です。',
    '3.5mmヘッドホン出力の有無は、確認した情報に記載がありません。',
    '購入前に確認すること'
  ].filter(s => body.includes(s)),
  new_phrases: [
    'この記事の想定読者', '比べる点は、指向性、サンプリングレートとビット深度、接続と給電です。',
    '用途別のおすすめ5選', '価格を重視するなら：Logicool G Blue Yeti Nano。',
    '掲載価格では5製品中最安の24bit/48kHz対応品を探している人。',
    '掲載5製品の中ではXLR対応はMV7+だけです。',
    'XLRで使う場合：掲載5製品の中ではXLR対応はMV7+だけです。',
    '外形寸法は日本語ユーザーガイド14ページに169.5mm／90mm／164.0mm（ヨーク含む高さ）と記載されています。',
    '公式仕様ページのHeadphone Amplifier欄にはヘッドホンアンプ出力',
    '買う前に確かめたいこと'
  ].filter(s => !body.includes(s))
};
console.log(JSON.stringify({ log, checks }, null, 2));
