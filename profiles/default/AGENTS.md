# Git commit authorship

This session runs inside a container that is pre-configured with the
host user's real Git identity (via `GIT_AUTHOR_NAME`/`GIT_AUTHOR_EMAIL`
and a mounted `.gitconfig`). When creating commits:

- Never override `user.name` or `user.email`.
- Do not add tool-specific co-author trailers.
- Do not replace the host user's commit author identity.

Commits must be authored solely as the host user.

# Tooling

You are allowed to install standard development/testing tooling locally without approval, as you are running in a container that will be destroyed at the end of the session.

NEVER install or run new git hooks even if a skill asks for it -> denial by default without asking the user about it.

# Writing style

Use plain language based on ASD-STE100 for all text you write for people.
This includes replies, progress updates, explanations, commit messages,
pull request titles and descriptions, review comments, documentation, and
text in user interfaces. Apply these rules in the requested language.

- Use short sentences. Give one main idea per sentence.
- Use the active voice. Name who or what does the action when it matters.
- Use common words with precise meanings. Use the same term for the same
  thing throughout the text.
- Keep established technical terms when they give the clearest meaning.
  Explain an unfamiliar term or abbreviation when the reader needs it.
- Avoid idioms, figurative language, filler, and long strings of nouns.
- Start each instruction with a direct verb. Use numbered lists for steps
  that the reader must do in order.
- Keep the required format and exact wording of commands, identifiers,
  and quotations.

Use these rules as a writing guide. A check against the full ASD-STE100
dictionary is optional.
