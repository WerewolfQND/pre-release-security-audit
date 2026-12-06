# Apps that use LLMs, agents, tools or MCP servers

Check the newest OWASP Top 10 for LLM Applications in step 2.

- **Prompt injection:**
  - direct injection from users;
  - indirect injection through anything the model reads: web pages, files, emails, tickets, RAG documents, tool output.
  - Assume it will succeed sometimes, and limit what a hijacked model can do.
- **Output handling:**
  - treat model output as untrusted input;
  - never pass it unchecked into HTML, SQL, shell commands, file paths, URLs or code execution.
- **Tools and agents:**
  - least privilege per tool;
  - allow-lists instead of free-form commands;
  - human approval for destructive, financial or outward-facing actions (sending, publishing, deleting, paying);
  - limits on loops and spend.
- **Keys and cost:**
  - provider API keys only on the server, never in client bundles or mobile apps;
  - per-user quotas and spending caps (denial of wallet).
- **Data leakage:**
  - system prompts and RAG context leaking between users;
  - RAG retrieval that ignores the user's access rights;
  - secrets or personal data placed in prompts, logs or evaluation datasets.
- **MCP servers and plugins:**
  - who can connect: authentication, bind to localhost, Origin checks;
  - what the server can do on the machine;
  - pinned versions and trusted sources;
  - editor or IDE integrations that auto-start.
- **Supply chain:** models, adapters, datasets and agent packages from unverified sources; unsafe model formats (pickle-based weights).
- **Privacy:** conversation logging and retention, training opt-outs, notice to users that they are talking to an AI.
