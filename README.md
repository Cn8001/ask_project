# ask

A small Bash command line tool that sends a prompt to an OpenAI compatible chat completions API and prints the reply as plain text.

## Requirements

- `bash`
- `curl`
- `jq`

## Setup

Set three environment variables before using the script:

```bash
export ASK_API_URL="https://api.groq.com/openai/v1/chat/completions"
export ASK_MODEL="llama-3.3-70b-versatile"
export ASK_API_KEY="your-api-key-here"
```

You can use any OpenAI compatible provider by changing `ASK_API_URL` and `ASK_MODEL`.

Make the script executable and put it on your `PATH`:

```bash
chmod +x ask
sudo cp ask /usr/local/bin/ask
```

## Usage

The user prompt can come from command line arguments, piped input, or both.

### Arguments only

```bash
ask "Establishment dates of" "Turkey" "Azerbaijan" "Japan"
```

```bash
ask "Create a bash one-liner to list files larger than 10MB using ls and awk"
```

### Command substitution

```bash
./ask "explain this shell command output:" "$(uname -a)"
```

### Piped input

```bash
cat script.sh | ask "Explain what this Bash script does in simple terms:"
```

### Alias example

You can build small tools on top of `ask` with aliases:

```bash
alias ask-fix="ask 'Correct any grammatical, spelling, or punctuation errors in the input text. Input text:'"
ask-fix Rhythim
```

## Known limitations

- The script talks to one endpoint only. It does not keep conversation history between calls.
- It does not support streaming output. The full response is printed at the end.
- It does not retry on network errors or rate limits.
- It reads the whole piped input into memory before sending, so very large inputs may be slow or rejected by the API.
- Error messages from the API are printed as raw JSON.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to report issues and send pull requests.
