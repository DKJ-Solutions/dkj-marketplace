# Changelog

## [Unreleased]

**0 / 1 patch entry** <!-- pending-tally -->

### DEPLOY: fix/5154-inbox-sweep-future-event-date · 20261215-125928Z

[`inbox-sweep`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sweep/SKILL.md) no
longer dates a Logbook Update at the appointment a mail announces: the Update carries the mail's time,
the announced date goes in the Agenda row and the text, and
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says an Update's event datetime is never later than its received property (#5154).

A future-dated Logbook note sat at the top of the Log table, filed in next year's folder, above
everything that had actually happened. A life-hub owner sees the log stay in real order.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: it changes one dating rule in one skill and its manual line.

**Score:** N/A

#### Pull Request

inbox-sweep: a Logbook note's Event date is never a future announced date

Plugins: dkj-specialists-lifehub

[PR #5156](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5156)

---

