import { _Lexer } from './core/Lexer';
import type { Token, MarkedToken } from './core/Tokens';

// Flatten nested tokens so a single selectable ArkUI Text owns the whole bubble.
export interface MarkdownRun {
  text: string;
  bold: boolean;
  italic: boolean;
  strike: boolean;
  code: boolean;
  heading: number;
  href: string;
  image: boolean;
  mention: number;
}

type Style = Omit<MarkdownRun, 'text'>;
const plain: Style = { bold: false, italic: false, strike: false, code: false, heading: 0, href: '', image: false, mention: -1 };
const entities: Record<string, string> = { amp: '&', lt: '<', gt: '>', quot: '"', '#39': "'", apos: "'", nbsp: '\u00a0' };

function unescapeText(text: string): string {
  return text.replace(/&(amp|lt|gt|quot|#39|apos|nbsp);/g, (_, key: string) => entities[key]);
}

function webLink(href: string): string {
  return /^https?:\/\//i.test(href) ? unescapeText(href) : '';
}

class Bubble {
  runs: MarkdownRun[] = [];

  constructor(private mentions: string[]) {}

  add(text: string, style: Style): void {
    if (!style.code && !style.href && this.mentions.length) {
      let start = 0;
      for (let at = 0; at < text.length; at++) {
        if (text[at] !== '@' && text[at] !== '＠') continue;
        const mention = this.mentions.findIndex(name => name && text.startsWith(name, at));
        if (mention < 0) continue;
        if (start < at) this.runs.push({ ...style, text: text.slice(start, at) });
        const name = this.mentions[mention];
        this.runs.push({ ...style, text: name, mention });
        start = at + name.length;
        at = start - 1;
      }
      text = text.slice(start);
    }
    if (text) this.runs.push({ ...style, text });
  }

  render(tokens: Token[], style: Style = plain, blocks = false, indent = ''): void {
    let first = true;
    for (const token of tokens) {
      const t = token as MarkedToken;
      if (t.type === 'space' || t.type === 'def') continue;
      if (blocks && !first) this.add('\n' + indent, plain);
      first = false;
      switch (t.type) {
        case 'heading': this.render(t.tokens, { ...style, bold: true, heading: t.depth }); break;
        case 'strong': this.render(t.tokens, { ...style, bold: true }); break;
        case 'em': this.render(t.tokens, { ...style, italic: true }); break;
        case 'del': this.render(t.tokens, { ...style, strike: true }); break;
        case 'link': this.render(t.tokens, { ...style, href: webLink(t.href) }); break;
        case 'image': {
          const href = webLink(t.href);
          this.add(unescapeText(t.text) || '[图片]', { ...style, href, image: !!href });
          break;
        }
        case 'code': this.add(t.text, { ...style, code: true }); break;
        case 'codespan': this.add(unescapeText(t.text), { ...style, code: true }); break;
        case 'br': this.add('\n' + indent, plain); break;
        case 'hr': this.add('────────────', style); break;
        case 'blockquote':
          this.add('┃ ', style);
          this.render(t.tokens, { ...style, italic: true }, true, indent + '┃ ');
          break;
        case 'list': {
          let index = 0;
          for (const item of t.items) {
            if (index) this.add('\n' + indent, plain);
            const bullet = t.ordered ? `${Number(t.start) + index}. ` : '• ';
            this.add(item.task ? (item.checked ? '☑ ' : '☐ ') : bullet, style);
            this.render(item.tokens, style, true, indent + '  ');
            index++;
          }
          break;
        }
        case 'table': {
          let header = true;
          for (const row of [t.header, ...t.rows]) {
            if (!header) this.add('\n' + indent, plain);
            for (let i = 0; i < row.length; i++) {
              if (i) this.add(' │ ', plain);
              this.render(row[i].tokens, { ...style, bold: header });
            }
            header = false;
          }
          break;
        }
        case 'paragraph': case 'text':
          if ('tokens' in t && t.tokens) this.render(t.tokens, style, false, indent);
          else this.add(unescapeText(t.text), style);
          break;
        case 'escape': this.add(unescapeText(t.text), style); break;
        default: this.add(/^<br\s*\/?>$/i.test(t.raw) ? '\n' : t.raw, style);
      }
    }
  }
}

export function markdownRuns(source: string, mentions: string[]): MarkdownRun[] {
  const bubble = new Bubble(mentions);
  bubble.render(_Lexer.lex(source, { gfm: true, breaks: true }), plain, true);
  return bubble.runs;
}
