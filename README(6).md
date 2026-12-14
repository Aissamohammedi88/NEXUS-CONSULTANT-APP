<div align="center">

# NEXUS Consultant App
### Expert CV Suite: a deterministic ATS scorer and AI CV coach that runs on your machine

**Your resume, scored by logic instead of a black box.**

![status](https://img.shields.io/badge/status-active-orange) ![scoring](https://img.shields.io/badge/scoring-deterministic-green) ![AI](https://img.shields.io/badge/AI-Pollinations%20(free)-blue) ![local](https://img.shields.io/badge/runs-100%25%20local-lightgrey)

</div>

---

## Why this exists

Many job seekers get a "29% ATS match" and are then told to pay hundreds or thousands of dollars to have their CV rewritten. Nobody explains how the score was calculated.

**NEXUS Consultant App** shows you everything:

- **Every point is explained.** The score is computed by a rule-based engine, not by an AI guessing.
- **The same CV always gets the same score.** No randomness, no hallucination.
- **Your CV stays with you.** Scoring runs locally, and no account is needed.
- **You get an action plan**, not just a number.

> No paid "career consultant" required. The consultant is the app.

---

## Features

| Module | What it does |
|---|---|
| **Dashboard** | Overview of every analyzed CV: count, average score, best score, grade distribution, per-category breakdown and API response time. |
| **ATS Analyzer** | Scores a CV with **NEXUS://SCORE-ENGINE v2.0**, a deterministic engine with no AI in the scoring, and tells you exactly what to improve. |
| **AI Pollination** | Four expert AI agents review your CV in parallel: **Recruiter**, **Software Architect**, **Strategist** and **Writer**. A final pass then cross-pollinates their ideas into concrete priorities. |
| **README Editor** | Writes and structures README files for your projects, so your public code reads as well as your CV. |
| **CV Generator** | Drafts and restructures your CV from your real experience. |

### Scoring categories (prose mode, capped at 400 points)

The engine scores 10 categories: claimed languages and skills, experience, seniority, public links and code, standard sections, action bullets, contact details, document density, education and certifications. Each CV gets a total score, a letter grade and a per-category breakdown, so you can see exactly where points were lost.

---

## Quick start

**Requirements:** Node.js 18 or newer, and npm.

```bash
git clone https://github.com/Aissamohammedi88/nexus-consultant-app.git
cd nexus-consultant-app
npm install
npm run dev
```

Then open the address shown in the terminal, usually `http://localhost:3000`.

To build for production:

```bash
npm run build
npm start
```

### AI configuration (optional)

Scoring needs no AI and no key at all.

The AI agents (AI Pollination, README Editor, CV Generator) use **[Pollinations](https://pollinations.ai)**, which works for free without a key but with rate limits. For higher limits, add a key to `.env.local`:

```env
POLLINATIONS_KEY=your_key_here
# Optional:
# POLLINATIONS_MODEL=openai
```

---

## Demo data

The app ships with demo CVs, so you can see the scoring work right away:

| CV | Score | Grade |
|---|---|---|
| A strong, detailed CV | ~350 / 400 | C |
| A mid-level CV | ~265 / 400 | C |
| A weak, generic CV | ~62 / 400 | E |

A short CV with no sections, links or measurable results scores low, and the app tells you why.

---

## Project principles

1. **Deterministic first.** Scores come from rules you can read, not from a model's mood.
2. **Explainable.** Every score comes with its breakdown and an action plan.
3. **Local and private.** Your CV is not uploaded for scoring.
4. **Free.** No paywall between a candidate and an honest review.

---

## Roadmap

- [ ] Match a CV against a specific job description
- [ ] Export the improved CV as PDF and DOCX
- [ ] Multi-language scoring (FR / EN)
- [ ] Choose your own AI provider, including fully local models
- [ ] Batch scoring for recruiters

---

## Contributing

Contributions are welcome:

1. Fork the repository.
2. Create a branch: `git checkout -b feature/my-idea`
3. Commit your changes and open a pull request.

If you change the scoring rules, please include before and after scores on the demo CVs.

---

## License

MIT, see [`LICENSE`](LICENSE).

---

<div align="center">

Built by **[Aissa Mohammedi](https://github.com/Aissamohammedi88)**, part of the Nexus ecosystem.

*If this app saved you from paying for a "CV expert", give it a star ⭐*

</div>
