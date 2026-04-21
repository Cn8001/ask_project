#!/usr/bin/bash

set -euo pipefail

for cmd in curl jq; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ask: required command '$cmd' is not installed" >&2
        exit 127
    fi
done

: "${ASK_API_URL:?ask: environment variable ASK_API_URL is not set}"
: "${ASK_MODEL:?ask: environment variable ASK_MODEL is not set}"
: "${ASK_API_KEY:?ask: environment variable ASK_API_KEY is not set}"

arg_prompt=""
if [ "$#" -gt 0 ]; then
    arg_prompt="$*"
fi

stdin_prompt=""
if [ ! -t 0 ]; then
    stdin_prompt="$(cat)"
fi

if [ -n "$arg_prompt" ] && [ -n "$stdin_prompt" ]; then
    user_prompt="${arg_prompt}"$'\n'"${stdin_prompt}"
elif [ -n "$arg_prompt" ]; then
    user_prompt="$arg_prompt"
elif [ -n "$stdin_prompt" ]; then
    user_prompt="$stdin_prompt"
else
    echo "Usage: ask <prompt...>                  prompt from arguments" >&2
    echo "       cmd | ask                        prompt from piped input" >&2
    echo "       cmd | ask <prompt...>            combine both" >&2
    exit 1
fi

system_prompt="You are ask, a CLI tool that helps the user ask quick questions from the terminal. Output plain text only. No markdown, no code fences unless the user asks for code, no yapping. Keep the answer short, direct, and useful."

payload=$(jq -n \
    --arg model "$ASK_MODEL" \
    --arg system "$system_prompt" \
    --arg user "$user_prompt" \
    '{
        model: $model,
        messages: [
            {role: "system", content: $system},
            {role: "user", content: $user}
        ]
    }')

http_body=$(mktemp)
trap 'rm -f "$http_body"' EXIT

http_code=$(curl -sS -o "$http_body" -w '%{http_code}' \
    "$ASK_API_URL" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $ASK_API_KEY" \
    -d "$payload")

if [ "$http_code" -lt 200 ] || [ "$http_code" -ge 300 ]; then
    echo "ask: API request failed with HTTP $http_code" >&2
    cat "$http_body" >&2
    echo >&2
    exit 1
fi

content=$(jq -r '.choices[0].message.content // empty' <"$http_body")
if [ -z "$content" ]; then
    echo "ask: no content in response" >&2
    cat "$http_body" >&2
    echo >&2
    exit 1
fi

printf '%s\n' "$content"
