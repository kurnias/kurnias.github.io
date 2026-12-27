---
layout: post
title: "Markdown Demo: Complete Feature Showcase"
date: 2026-03-28
# Theme showcase, kept as a Markdown reference but not published (2026-12-27).
published: false
---

## Headings

# H1 Title (rarely used in posts)
## H2 Section
### H3 Subsection
#### H4 Minor Section

---

## Text Formatting

This is **bold text**  
This is *italic text*  
This is ***bold + italic***  

You can also use ~~strikethrough~~.

Inline code example: `const port = 3000;`

---

## Paragraph & Line Break

This is a normal paragraph. Markdown should render spacing cleanly.

This is a new paragraph.

Line break here →  
Next line continues.

---

## Lists

### Unordered List

- Item one
- Item two
  - Nested item
  - Another nested item
- Item three

### Ordered List

1. First step
2. Second step
3. Third step

---

## Links

- External: [Visit sind.hu](https://sind.hu)
- GitHub: [Nextkyll Repo](https://github.com/kurnias/nextkyll)

---

## Blockquote

> This is a blockquote.
>
> Useful for notes, highlights, or quotes.
>
> — Sindhu Kurnia

---

## Images

### Single Image

![Sample Image](https://picsum.photos/800/400)

### Multiple Images (gallery-like)

![Img1](https://picsum.photos/400/300)
![Img2](https://picsum.photos/401/300)
![Img3](https://picsum.photos/402/300)

---

## Code Blocks

### Plain Code

```
This is a plain code block.
No syntax highlighting.
```

### JavaScript

```js
function greet(name) {
  return `Hello, ${name}`;
}

console.log(greet("Sindhu"));
```

### Bash

```bash
git add .
git commit -m "add markdown demo"
git push origin main
```

### JSON

```json
{
  "project": "nextkyll",
  "type": "jekyll-theme",
  "author": "Sindhu Kurnia"
}
```

---

## Table

| Feature        | Status |
|----------------|--------|
| Bold           | OK     |
| Italic         | OK     |
| Code Highlight | OK     |
| Tables         | OK     |
| Images         | OK     |

---

## Horizontal Rule

---

## Mixed Content Stress Test

Here is a paragraph with **bold**, *italic*, and `inline code`.

> Followed by a quote block to test spacing consistency.

- List after quote
- Another item

```js
// code after list
const status = "working";
```

---

## Checklist

Use this post to verify:

- Typography scale (H1–H4)
- Spacing consistency
- Code block styling
- Inline code visibility
- Image responsiveness
- List indentation
- Table rendering

---

## Final Note

If anything looks off visually, it means:

👉 the theme needs adjustment, not the content.
