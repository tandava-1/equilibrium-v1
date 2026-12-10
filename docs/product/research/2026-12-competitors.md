# Competitor pass: in-the-moment and emotion-regulation apps

_10 Dec 2026, Claude Code (away run). Sources are store listings, help pages
and reviews, linked per section. Store text is written by the developers;
treat feature claims as claims._

## What Equilibrium is, for comparison

An "I'm triggered" SOS (three scripts, 1-minute breathing, 5-4-3-2-1
grounding, 10-minute step-away, visible emergency guidance), then capture
and reflection with local rules proposing fields the user confirms, and
progress that counts missing data openly. Local-only, no account, no AI.

## The apps

### Headspace — SOS sessions
- SOS is a category of short guided meditations named for the moment:
  "Panicking", "Losing your temper", "Flustered", "Work crisis", "Burned out".
  Found under Explore → Meditate → SOS.
  ([help](https://help.headspace.com/hc/en-us/articles/360011671953-Where-are-SOS-sessions),
  [Losing your temper SOS](https://www.headspace.com/content/meditation/losing-your-temper-sos/61),
  [Work crisis SOS](https://www.headspace.com/content/meditation/work-crisis-sos/1026))
- The Apple Watch app has an SOS mode that uses Health data to spot stress or
  anger, names the state, then offers content.
  ([T3](https://t3.com/home-living/wellness/your-apple-watch-just-got-a-new-version-of-headspace-this-is-the-feature-im-excited-about))
- **Take:** entry by named state ("I'm losing my temper") rather than by
  tool. Automatic detection is out for us (AGENTS.md: no automated crisis
  detection).

### Calm — "Emergency Calm"
- No dedicated SOS button found; "Emergency Calm" is a ~3-minute guided
  track. Many unrelated "Calm SOS" apps sell a one-tap panic button with
  breathing and grounding.
  ([Calm player](https://www.calm.com/app/player/iVIfR3JLJx),
  [example third-party SOS app](https://apps.apple.com/app/id6756827012))
- **Take:** the one-tap SOS is a crowded, commodity idea. Equilibrium's
  difference is what happens *after*: the linked reflection and honest
  progress.

### Finch — self-care pet
- Guided breathing, journaling prompts, a "rant" option, goals, all wrapped
  in caring for a pet. Reviews: motivating for some, the reward wears off for
  others; one reports crashes deleting data.
  ([App Store](https://apps.apple.com/app/id1528595748),
  [YourStory review](https://yourstory.com/2022/06/app-review-self-care-pet-finch-gamifies-mental-wellbeing/amp))
- **Take:** gamification is a product direction, not a fix. Data-loss
  complaints back our export/import and dedupe work.

### Bearable — symptom and mood tracker
- Tracks mood and anything else; shows correlations with sleep, food,
  stress, habits. Data on their servers (encrypted), withdrawing consent
  means deleting the account.
  ([App Store](https://apps.apple.com/app/id1482581097),
  [Mozilla Privacy Not Included](https://foundation.mozilla.org/privacynotincluded/bearable/))
- **Take:** "what tends to come before my triggered moments" is the
  correlation idea, done locally. Needs enough data and a threshold rule,
  which the handoff deferred ("four-week evidence-threshold trends").

### DBT Coach and DBT diary-card apps
- DBT Coach: diary card for skills and target behaviours, summaries,
  lessons, an AI coach, clinician sharing.
  ([App Store](https://apps.apple.com/us/app/id1452264969))
- Simple DBT Skills Diary Card added a free **chain analysis** tool
  (vulnerability → trigger → links → behaviour → consequences).
  ([App Store](https://apps.apple.com/us/app/id666921665))
- Radically DBT exports journal + diary card for a therapist.
  ([App Store](https://apps.apple.com/lu/app/radically-dbt/id6751303934))
- **Take:** Equilibrium's reflection is close to a light chain analysis
  already. A "share with my therapist" export (PDF or printable page) is the
  recurring feature in this group.

### How We Feel (Yale Center for Emotional Intelligence)
- Check-in on a colour-coded emotion grid (pleasantness × energy), refine to
  a named feeling, custom words; suggested tools after a check-in; trends;
  PDF export of a week or month; free, no ads.
  Reviewers ask for intensity ratings and logging after the fact.
  ([App Store](https://apps.apple.com/us/app/id1562706384?l=en-us))
- **Take:** "suggest a tool after naming the feeling" and the PDF export.
  Equilibrium already has intensity (0–10) and back-dated moments, which are
  exactly what HWF users ask for.

## What this means for Equilibrium

Where we are already ahead: local-only with no account (Bearable and DBT
Coach store data server-side); missing data shown honestly; back-dated
moments and intensity.

Ideas, all needing a product call (raised in the away-run questions):

1. **Printable summary for a therapist** — a week/month page the user prints
   or saves as PDF from the browser (no new network, no new permission).
   Seen in How We Feel, Radically DBT, DBT Coach.
2. **SOS entry by named state** — "I'm about to snap", "I'm panicking",
   "I'm shutting down" leading to the matching script and tool, instead of
   tools first. Headspace's model.
3. **Step-away timer on iOS** — web has a 10-minute countdown; iOS shows
   only text. Parity is a choice (and whether to notify when it ends, which
   needs notification permission).
4. **"What tends to come before" pattern view** — local correlations once
   there are enough moments; needs the threshold rule the handoff deferred.

Built without a product call (this slice): the web step-away timer's
"return around" time and countdown text no longer reset when the SOS page
redraws mid-exercise (see CONTEXT.md log, 10 Dec).
