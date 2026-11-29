# Lessons Learned Register (Global)

This is the skill's single global register - it travels with the skill and applies to every script, tool, and project the skill touches. Project-local copies are no longer used.

> One entry per mistake, appended at the bottom.
> A lesson is only logged once - check existing entries and `references/pitfalls.md` before appending.
> The register starts empty: promoted rules live in the skill body and `references/pitfalls.md`, not here.

---

## How To Use This Register

1. **Before building:** read this file's tail. If a listed lesson applies to the current task, follow its rule.
2. **Append immediately** when any of these happens:
   - The user corrected your output (naming, structure, a rule you got wrong)
   - A delivered script crashed or failed at runtime (PS 5.1 incompatibility, XAML parse error, auth failure, culture-related date bug)
   - You hit a non-obvious pitfall not already in `references/pitfalls.md`
   - You discovered a new environment constraint (PS version, module availability, policy)
3. **Entry format:**

```markdown
## YYYY-MM-DD | <tool name> | <area>
- **Mistake:** what was done wrong
- **Cause:** why it happened
- **Fix:** what actually solved it
- **Rule:** the reusable rule, imperative
```

4. **Rules:** dedupe against this register and `references/pitfalls.md` before appending; entries are evidence-based (no speculation); one line per field.
5. **Promotion:** when a rule has proven itself twice, propose promoting it into `references/pitfalls.md` (ask the user), then log it in the Promotion Archive below.

---

## Promotion Archive

No promotions recorded yet.
