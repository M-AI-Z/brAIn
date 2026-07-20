# Adapters

Optional external services belong behind interfaces here. The core project
continues to run without them.

## G-002 GPT-5.6 integration status

The implemented provider boundary lives in `game/learning/` because it is a
domain-facing contract, not a network transport. It targets the documented
`gpt-5.6` alias and supports four allow-listed tasks: rewrite a deterministic
explanation, suggest a bounded experiment, explain a detected concept, or
compare two structured experiment summaries.

Status is **schema and mock only**. No HTTP client, SDK, endpoint call, startup
request, paid request, or interactive API toggle is present. Setting
`OPENAI_API_KEY` does not activate a call. This is intentional, honest fallback
behavior—not evidence that a hosted response succeeded.

The exact remaining manual integration step is to implement and review one
replaceable transport that consumes `OptionalOpenAIExplanationProvider.build_request`
and the OpenAI Responses API, then:

1. register any new SDK/dependency or document the built-in HTTPS decision;
2. add an explicit UI action and disclosure of the displayed structured fields;
3. keep the provider disabled until that user action and environment credential
   are both present;
4. enforce the documented 15-second timeout, concise request, and 2,000-character
   validated output bound without logging credentials or response secrets;
5. fall back locally for missing key, timeout, HTTP/API error, malformed output,
   or unsupported claim;
6. add mocked transport tests and conduct a separately authorised, user-funded
   manual call; never call the paid service from automated tests.

Only the current decision record, detected concepts, selected audience, or two
bounded experiment summaries may be sent. Never send screenshots, local paths,
full logs, credentials, personal data, or unrelated content. API pricing is
external and user-controlled; local mode remains complete and free of API cost.
This boundary requires a new security and privacy review before activation.
