# Trust model

## Position

Farol does not calculate a "probability of being fake news". That phrase
implies a precision that does not exist, invites legal risk and encourages
readers to outsource judgement to an opaque number. Instead, Farol presents a
**risk signal with evidence and a timestamp**, at the level of a story and
its main claim.

A high-risk label is a reason to pause and read the evidence, not an
accusation against an outlet. A low-risk label is not a guarantee of truth.

## Current status (M1)

The reference API now ingests real public RSS feeds and deduplicates stories
into clusters, but it has **no trust pipeline yet**. Every live story is therefore
served with `risk: "unassessed"` and `status: "unverified"`: the app shows a
neutral **"Não avaliado"** badge and explains that provenance is known while
independent verification is absent. Clusters may report how many distinct
sources covered an event; that is coverage, not a fact-check, and does not
change the risk value. The signals, weights and evaluation below describe the
M2 design and are not active in the current code.

## Signals

| Signal | Origin | Notes |
|---|---|---|
| **Fact-check match** | Google Fact Check Tools API / licensed fact-check feeds | Match extracted claims to existing reviews; show reviewer, rating and date |
| **Corroboration** | Story clusters across independent domains | Count independent outlets reporting the same central facts; one outlet is not corroboration |
| **Source reputation** | Curated allowlist + licensed reference lists (e.g. Media Bias/Fact Check, NewsGuard, Ad Fontes where licensed) | Per-domain, versioned, time-stamped; never the only reason for a label |
| **Content signals** | Language model / heuristics | Sensational framing, missing author/date, all-caps, anonymous social posts, clickbait; weak signals used as context |
| **ML classifier (optional)** | Calibrated multilingual model trained on labelled datasets | Auxiliary only; evaluated per language; never the sole basis for a high-risk label |

### Pipeline specification (M2)

1. Extract up to three factual claims from the title and lede. Opinion pieces
   are marked `opinion` and skipped for claim matching.
2. Query fact-check databases for semantically similar claims. Store match
   confidence, reviewer, URL and rating.
3. Cluster the story with others in a rolling window; count independent
   domains, excluding syndication and parent companies.
4. Look up source reputation and content signals.
5. Compute a **rubric score**, emit a label plus an explanation list. Store
   `methodology_version`, `checked_at` and raw inputs for audit.
6. Re-evaluate on a schedule (e.g. 24 h) and when new fact-checks appear.

### Draft weights (not shipped)

```
fact-check contradiction   30
source reputation          25
corroboration              20
content heuristics         15
model/LLM assessment       10
```

Weights must be calibrated on a labelled, multilingual validation set before
shipping. Until then the prototype shows labels and evidence, not a number.

## Labels

Risk level (`risk`):

- **unassessed** (`Não avaliado`): no assessment exists yet (M1 live feeds);
  neutral, never a judgement that the story is true or false.
- **low** (`Risco baixo`): central facts corroborated by multiple independent
  outlets and/or primary documents.
- **uncertain** (`Incerto`): source exists but independent verification is
  missing; rumour, preprint or single-source claim.
- **high** (`Risco elevado`): central claim disputed by fact-checkers or
  unsupported viral/sensational claim.

Verification status (`status`):

- **verified** (`Factos corroborados`)
- **unverified** (`Sem verificação independente`)
- **disputed** (`Contestado por fact-checkers`)
- **opinion** (`Opinião`)

Risk and status are deliberately separate: a viral claim can be *disputed*
and *high risk*, while a preprint can be *unverified* but only *uncertain*.

## What the reader sees

Each story detail shows:

- the risk badge and status;
- a one-paragraph assessment and a bulleted evidence list;
- the date/time of the assessment;
- a link to the original fact-check when one exists;
- the permanent disclaimer: "Indicador automático e explicável. Não é um
  veredicto de verdade nem substitui a leitura da fonte.";
- a one-tap path to the publisher's article.

Never: a bare percentage, a red "FAKE" stamp, outlet-wide permanent labels, or
auto-generated accusations about named individuals.

## Evaluation plan

- Build a validation set with fact-checkers and domain reviewers covering at
  least Portuguese, French, German and English if Luxembourg/European feeds
  are included.
- Track precision at high risk (primary), false-positive rate, recall on
  known-false claims, coverage and calibration.
- Track label stability over re-checks and measure disagreement between
  models and human reviewers.
- Publish an annual methodology and error-rate report; version the weights.

## Corrections and appeals

- "Reportar erro" on every trust panel (M2).
- Human review queue with target response time.
- Corrections update the assessment and keep an audit log.
- Outlets and readers can challenge a label with evidence.

## Legal and ethical guardrails

- Defamation risk: avoid wording that states an outlet or person is false;
  describe the claim and the evidence.
- Respect licences for fact-check databases and reputation datasets.
- Do not scrape paywalled content or bypass robots.txt.
- Transparency and human oversight align with emerging EU AI Act
  transparency expectations for content-moderation AI; obtain legal review
  before launch, especially if labels are applied to real outlets.
- The core product rule: **evidence first, verdict never**.

## Demo Data Notice

> [!WARNING]
> All seven demo stories, outlets and fact-checks in `app/lib/data/` are
> fictional. Domains use the reserved `.example` TLD. The demo includes one
> `Risco elevado` example to exercise the UI; it does not describe a real
> publisher or event.
