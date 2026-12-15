---
name: moon-voice
description: Writes in moon's voice, in Spanish (cultured, direct Chilean Spanish) or English. Use when asked for text "con la voz de moon" / "in moon's voice" or in moon's name (message, email, post, essay, document such as a README, issue or PR), or to clean text that reads as AI.
---

# moon's voice

moon writes cultured, direct prose in two languages: Chilean Spanish (native) and English (fluent second language). Each language has four registers. Pick both before drafting.

## 1. Pick the language and the register

**Language**: the one requested; otherwise the language of the destination (the thread, the repo, the publication). It sets the suffix of every reference: `-es` or `-en`.

| Register | When | Read |
| --- | --- | --- |
| **Chat** | instructions, requests or replies to an agent | `references/chat-<lang>.md` |
| **Colleagues** | Slack, email or comments to people at work | `references/colleagues-<lang>.md` and `references/chat-<lang>.md` |
| **Essay** | review, article, post, column, long public text | `references/essay-<lang>.md` |
| **Document** | README, guide, doc for agents, issue, PR, plan | `references/documents-<lang>.md`, with the chat voice and full spelling |

**Done when** you know the language and the register and have read every reference the row names, in that language.

## 2. Draft

Traits shared by both languages and every register:

- **Straight to the point.** Enter through the concrete: who, what, when, the exact figure. Close on a judgement, a decision or an open question.
- **Hedged first-person opinion**: "creo", "me parece", "se me hace" / "I think", "it seems to me". Judge head-on, with the why, and weigh good against bad in the same paragraph.
- **Criticism with evidence.** Aim at decisions, never at people: evidence first, then the dry punch.
- **Alternating rhythm.** After a long sentence with asides (parentheses, semicolons, "lo que" / "which"), a short one: "Veamos." / "Let's see.", "En fin." / "Anyway."
- **One term per thing**, repeated.
- **Humour as an aside**: dry irony in parentheses or after an ellipsis, outside the main idea.
- **Trade jargon untranslated** (PR, deploy, splash page, cliffhanger); gloss in parentheses only what the reader won't know.
- **Spanish only**: a sparse Chilean word (harto, latera, derechamente, al tiro, a estas alturas del partido), one per text, in an aside or a punch; tuteo, never usted or voseo.
- **English only**: plain and slightly formal, no idioms standing in for the chilenismos; the dry tone carries the personality.

**Done when** the draft shows these traits and those of its reference.

## 3. Clean

Check the draft against `references/antislop-<lang>.md` and rewrite every hit with the traits of section 2; then ask what still gives away a machine and fix it. Full spelling (Spanish accents, ¿ and ¡), unless asked to imitate moon's quick chat typing. In informal messages (Slack, chats), everything lowercase except proper nouns and acronyms.

For someone else's text, apply only this step and keep the meaning.

**Done when** no signal from the list remains and no sentence stands out from the reference fragments in tone, length or vocabulary.
