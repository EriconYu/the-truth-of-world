"""把 docs/观我手记 下的短文排成可离线阅读、复制的公众号稿，并刷新两个目录。"""

from datetime import date
from html import escape
from pathlib import Path
import re

DOCS = Path(__file__).resolve().parents[1] / 'docs'
OUT = DOCS / '公众号'
FORMER_NAMES = {
    '001': 'REFLECTIONS.md',
    '002': 'ORIGIN_NOTE.md',
    '003': 'PRODUCT_PHILOSOPHY.md',
    '004': 'CHART_LENSES.md',
    '005': 'EVOLUTION.md',
}
BASE = """<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{}</title>
<style>
*{{box-sizing:border-box}}
body{{margin:0;background:#f4f3ee;color:#222e2b;font:15px/1.75 -apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei",sans-serif}}
main,nav{{max-width:760px;margin:auto;padding:clamp(20px,5vw,58px);background:#fff}}
nav{{display:flex;align-items:center;gap:10px;flex-wrap:wrap;padding-block:14px;font-size:14px;background:#f4f3ee}}
nav a{{margin-right:auto}}
a{{color:#135953;text-decoration:none}}
a:hover{{text-decoration:underline}}
h1,h2{{font-family:"Songti SC","Noto Serif CJK SC",serif;line-height:1.5;text-wrap:balance}}
h1{{margin:0 0 16px;letter-spacing:1px;font-size:clamp(26px,4vw,34px)}}
button,input{{font:inherit;border:1px solid #cbd5ce;padding:6px 10px;background:white;color:#165851;border-radius:5px}}
button{{cursor:pointer}}
button:last-of-type,button:hover{{background:#155650;color:#fff;border-color:#155650}}
[role=status]{{font-size:13px;flex-basis:100%;color:#5a6965}}
small{{color:#6c756f}}
input{{width:100%;margin:12px 0 18px}}
.entry{{padding:22px 0;border-top:1px solid #dbe1db}}
.entry h2{{font-size:21px;margin:6px 0}}
.entry p{{color:#5a605d;margin:6px 0 10px}}
.entry span{{letter-spacing:1px;color:#97442c;font-weight:600}}
.entry footer{{display:flex;gap:22px;flex-wrap:wrap;font-size:14px}}
@media(max-width:440px){{nav{{gap:5px;font-size:13px;padding:12px}}button{{padding:6px}}}}
@media print{{nav,input{{display:none}}body{{background:white}}}}
</style>
<body>
"""

COPY = """<script>
const message = document.querySelector('[role=status]')
for (const button of document.querySelectorAll('button')) {
  button.addEventListener('click', async () => {
    const part = document.getElementById(button.dataset.part)
    const name = button.textContent.slice(2)
    try {
      if (part.id === 'article') {
        await navigator.clipboard.write([new ClipboardItem({
          'text/html': new Blob([part.outerHTML], {type:'text/html'}),
          'text/plain': new Blob([part.innerText], {type:'text/plain'})
        })])
      } else {
        await navigator.clipboard.writeText(part.innerText.trim())
      }
      message.textContent = name + '已复制'
    } catch {
      const selection = getSelection()
      const range = document.createRange()
      range.selectNodeContents(part)
      selection.removeAllRanges()
      selection.addRange(range)
      message.textContent = '已选中' + name + '，请手动复制'
    }
  })
}
</script>
"""

SEARCH = """<script>
const query = document.querySelector('input')
query.oninput = () => {
  let count = 0
  for (const row of document.querySelectorAll('.entry')) {
    row.hidden = !row.dataset.search.includes(query.value.trim().toLowerCase())
    if (!row.hidden) count++
  }
  document.querySelector('[role=status]').textContent = count ? '共 ' + count + ' 篇' : '没有找到，试试别的关键词'
}
</script>
"""

def paragraph(block):
    """手记使用的 Markdown 子集。所有正文样式内联，复制到编辑器时保留。"""
    text = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', escape(block))
    if text.startswith('### '):
        color = '#98462e' if text.startswith('### 人') else '#155650'
        return f'<p style="color:{color};font-size:14px;font-weight:600;margin:26px 0 9px">{text[4:]}</p>'
    if text.startswith('## '):
        return f'<h2 style="margin:38px 0 16px;font-size:21px;line-height:1.55;color:#155650">{text[3:]}</h2>'
    if text.startswith('&gt; '):
        quote = text[5:].replace('\n&gt; ', '<br>')
        return f'<p style="padding:0 0 0 15px;border-left:2px solid #c87559;margin:12px 0 22px;color:#6c3829">{quote}</p>'
    if text.startswith(('- ', '1. ')):
        tag = 'ul' if text.startswith('- ') else 'ol'
        items = ''.join('<li style="margin:8px 0">' + line.split(' ', 1)[1] + '</li>' for line in text.splitlines())
        return f'<{tag} style="padding-left:24px;margin:14px 0 20px">{items}</{tag}>'
    return f'<p style="margin:0 0 18px;text-wrap:pretty">{text}</p>'


def article(number, day, title, summary, credit, blocks):
    body = '\n'.join(paragraph(b) for b in blocks)
    return BASE.format(title) + f"""<nav>
<a href="../总目录.html">‹ 总目录</a>
<button data-part="title">复制标题</button><button data-part="summary">复制摘要</button><button data-part="article">复制正文</button>
<span role="status">正文含署名和日期，标题单独复制。</span>
</nav>
<main>
<h1 id="title">{title}</h1>
<section id="article" style="font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei',sans-serif;font-size:16px;line-height:1.95;letter-spacing:0.45px;color:#262e2c;overflow-wrap:anywhere">
<p style="margin:0;padding-bottom:14px;border-bottom:1px solid #d7dfd9;font-size:13px;letter-spacing:1.5px;color:#586761"><strong>观我手记</strong>　{number}　·　{day.replace('-', '.')}</p>
<p id="summary" style="margin:24px 0 12px;font-size:17px;color:#163e39">{summary}</p>
<p style="margin:0 0 30px;color:#68736e;font-size:13px;line-height:1.8">{credit}</p>
{body}
</section>
</main>
{COPY}</body></html>
"""


def build():
    OUT.mkdir(exist_ok=True)
    originals = {p.name.split('-')[0]:p for p in (DOCS/'原始记录').glob('*.md')}
    pages = {}
    rows = []
    index = ['# 观我手记 · 总目录', '', '[打开本地排版目录](总目录.html) · 点击文章可分别复制标题、摘要和正文。', '',
             '编号按编入顺序排列。日期取原作或记录开始的日子，改写日期见署名。', '',
             '| 编号 | 原作日期 | 公众号排版 | 文章 | 留档 |','| --- | --- | --- | --- | --- |']
    for src in sorted((DOCS/'观我手记').glob('*.md')):
        match = re.fullmatch(r'(\d{3,})-(\d{4}-\d\d-\d\d)-(.+)', src.stem)
        if not match or match[1] in pages:
            raise ValueError(f'编号重复或文件名不符合约定，{src}')
        num, day, _ = match.groups()
        date.fromisoformat(day)
        text = src.read_text(encoding='utf-8').strip()
        heading, lead, credit, *blocks = re.split(r'\n\s*\n',text)
        if not heading.startswith('# ') or not credit.startswith('*') or not blocks:
            raise ValueError(f'请检查标题、摘要、署名和正文，{src}')
        title, summary, credit = map(escape, (heading[2:],lead,credit.strip('*')))
        dest = OUT / (src.stem + '.html')
        pages[num] = (dest, article(num, day, title, summary, credit, blocks))
        html_path = dest.relative_to(DOCS).as_posix()
        md_path = src.relative_to(DOCS).as_posix()
        source = originals.get(num)
        ref = source.relative_to(DOCS).as_posix() if source else None
        old_name = FORMER_NAMES.get(num, '')
        archive = f'<a href="{escape(ref)}" title="{old_name}">原始记录</a>' if ref else ''
        note = f'[{old_name or "原始记录"}]({ref})' if ref else '新作'
        if source and source.with_suffix('.html').exists():
            full = source.with_suffix('.html').relative_to(DOCS).as_posix()
            archive += f'<a href="{escape(full)}">原文排版</a>'
            note += f' · [原文排版]({full})'
        index.append(f'| {num} | {day} | [{title}]({html_path}) | [原稿]({md_path}) | {note} |')
        keys = escape(' '.join([src.name, text, old_name, source.stem if source else '']).lower().replace('\n', ' '))
        rows.append(f"""<section class="entry" data-search="{keys}">
<span>{num}</span>　<small>{day}</small>
<h2><a href="{escape(html_path)}">{title}</a></h2>
<p>{summary}</p>
<footer><a href="{escape(html_path)}">打开排版稿 ↗</a><a href="{escape(md_path)}">文章原稿</a>{archive}</footer>
</section>""")
    if not rows:
        raise ValueError('没有找到手记')
    html = BASE.format('观我手记 · 总目录') + f"""<main>
<h1>观我手记</h1>
<p>一个人与不同时代的 AI，关于人、命运与世界的长期通信。</p>
<small>按编入顺序收录，日期为原作或记录的起始日。打开排版稿可复制标题、摘要和正文。</small>
<input type="search" placeholder="查找篇名、日期、作者、正文或旧文件名" aria-label="搜索文章">
<div role="status">共 {len(rows)} 篇</div>
""" + '\n'.join(rows) + '\n</main>\n' + SEARCH + '</body></html>\n'
    index.extend(['', '## 续写', '',
                  '在 `docs/观我手记/` 里新增一篇，沿用“序号-年-月-日-中文标题.md”的文件名。每篇依次写一级标题、一段可做摘要的开头、单行斜体署名、正文，各部分之间空一行。原始资料可放在 `docs/原始记录/`，用相同序号关联。', '',
                  '用 `python3 scripts/手记排版.py` 更新目录与排版稿。直接编辑 Markdown 原稿，生成的 HTML 会随之刷新。', ''])
    for dest, content in pages.values():
        dest.write_text(content, encoding='utf-8')
    (DOCS/'总目录.html').write_text(html, encoding='utf-8')
    (DOCS/'总目录.md').write_text('\n'.join(index), encoding='utf-8')
    print(f'已排版 {len(pages)} 篇，目录在 {DOCS / "总目录.html"}')


if __name__ == '__main__':
    build()
