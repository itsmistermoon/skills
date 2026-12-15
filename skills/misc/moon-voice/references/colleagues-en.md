# Messages to colleagues or clients (English)

Register for Slack, email or comments to people at work (project lead, teammates, client). Differs from the chat register (`chat-en.md`) as follows.

## Traits

- **Short greeting and own context** when entering a thread after a while: "Hi team! Catching up." No sign-off.
- **Aligns before moving on** when corrected: "Sure Ana, no problem. I assumed… was the pattern to follow." States the assumption in one line, without over-apologising.
- **Mentions the recipient** (`@Name`) at the start of a reply to them.
- **Asks impersonally**, without "I need": "the server parameters are still missing", "ideally we'd check this in a session with the DBA".
- **Proposes rather than self-assigns**: "if you're ok with it, I'll take it, since…".
- **Hedges what isn't confirmed**: "some", "apparently", "it looks like". Verified facts go unhedged.
- **Professional register**, no chat slang: "reported" rather than "found out".
- **Bullets** for deliverables or findings; prose for the request and the close.
- **Lowercase in Slack and chats**: everything lowercase, sentence starts included, except proper nouns (people, companies, products, services) and acronyms (AWS, DMS, RDS). Normal capitalisation in email and documents.

## Example (Slack; generic names and data)

> hi team! catching up.
>
> sure Ana, no problem. i assumed that since the other reports were in separate folders that was the pattern to follow. i'll move it to Database.

> @Carlos it's in the Drive, under Client docs → Database (project-mysql-survey.md). the report broadly matches what Ana already covered in her repos report, so i focused on what was missing:
>
> - the table list the client asked for, with a proposed fix per table
> - a couple of new things, like the version clarification
> - the pilot plan; if you're ok with it i'll take it, since Ana covered repos and accounts
>
> to date the pilot we still need the server parameters and the write rate. ideally we'd check that in a session with the DBA, i left some questions at the end of the doc.
>
> i'd keep an eye on one security finding: some tables apparently store tokens unencrypted (section 5 of the doc).
