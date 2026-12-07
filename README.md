# Deploy and Host DeepTutor on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/deeptutor-server?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=deeptutor)

[DeepTutor](https://github.com/HKUDS/DeepTutor) is an open-source personal AI tutor from the University of Hong Kong's Data Intelligence Lab. It brings chat, quizzes, deep research, step-by-step problem solving, visual explanations, reading and mastery paths together in one learning workspace, grounded in your own documents and with a memory you can inspect. This template runs a pinned DeepTutor release as one service, with sign-in turned on from the first boot and everything it keeps on a Railway volume.

## About Hosting DeepTutor

- **Nobody can claim it.** Upstream starts with sign-in off, and with sign-in on but no admin, whoever opens `/register` first becomes the admin. This template turns sign-in on before the app starts and creates the administrator from `ADMIN_USERNAME` and a generated `ADMIN_PASSWORD`, so self-registration is closed from the first second.
- **Accounts for a class or a team.** The admin adds people under **Admin > Users**. Each account gets its own workspace, notebooks and memory; ordinary users can't see the admin pages or each other's data.
- **Everything on a volume.** Accounts, provider keys, knowledge bases, notebooks, memory and settings live in `/app/data`, a Railway volume, so they stay across redeploys and upgrades. Sessions stay signed in across redeploys too.
- **Bring your own model.** Add an OpenAI, Anthropic, Gemini, DeepSeek, OpenRouter, Ollama or other provider key in **Settings > Language models** after you sign in. The key is stored on the volume, not in a Railway variable.
- **A clear page instead of a crash loop.** If the volume is missing or `ADMIN_PASSWORD` is too short, the service shows a page that says what to fix and creates nothing.

## Common Use Cases

- A private AI tutor that learns what you know and quizzes you on your own course material
- A shared tutor for a class, a study group or a training team, with one account per learner
- Deep research and cited answers over a library of PDFs, notes and papers
- Step-by-step solutions, practice questions and mastery paths for exam preparation

## Dependencies for DeepTutor Hosting

- An API key for at least one LLM provider (OpenAI, Anthropic, Gemini, DeepSeek, OpenRouter and others), or an Ollama or vLLM server you can reach over the internet
- Optional: an embedding model for knowledge bases (most providers above offer one)

### Deployment Dependencies

- [DeepTutor on GitHub](https://github.com/HKUDS/DeepTutor)
- [DeepTutor documentation](https://deeptutor.info)
- [Template source on GitHub](https://github.com/two-workspaces/deeptutor)

### Implementation Details

**Sign in.** Open the service's Railway domain. Sign in as `admin` (or the `ADMIN_USERNAME` you set) with the `ADMIN_PASSWORD` from the service's **Variables** tab.

**Add a model.** Go to **Settings > Language models**, add your provider and key, and pick a model. Add an embedding model there too before you build a knowledge base.

**Add people.** Under **Admin > Users**, create accounts. A new user is asked to change the password at first sign-in.

**Change the admin password** in the app. `ADMIN_USERNAME` and `ADMIN_PASSWORD` are read only on the first boot: editing them afterwards has no effect.

**Resources.** On Railway, DeepTutor (the FastAPI backend and the Next.js web app in one container) used about 0.2 GB of RAM idle and under page and API traffic, and it ran at a 0.5 GB limit, so it fits the Free plan. Document conversion, large knowledge bases and long research runs use more: give it 1 GB if you index many documents.

Notes and limits:

- The tutor's code-execution tool (used to write Word, PDF, PowerPoint and Excel files) runs as a restricted process inside the container, without upstream's separate sandbox container. Upstream offers it in that setup to administrators only, so ordinary users' chats don't get it.
- Upstream's built-in "update" button doesn't apply on Railway. Each template update pins a newer DeepTutor release.
- Back up the volume before upgrades. Railway volumes aren't a portable backup.

## Why Deploy DeepTutor on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying DeepTutor on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
