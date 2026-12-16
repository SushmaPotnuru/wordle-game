# Wordle API – Pravallika's Responsibilities

## Function names, inputs, and outputs

| Function name | Inputs | Outputs |
|---|---|---|
| `register_bot/1` | Bot name | Bot ID and cookie returned by the API |
| `create_game/3` | Bot ID, cookie, overwrite option (`true` or `false`) | Game creation response or error |
| `submit_guess/2` | Bot ID, five-letter guess | Server response or error |
| `process_feedback/1` | Server response | Validated five-character R/G/Y feedback or error |
| `compare_words/2` | Secret word, guess | Five-character R/G/Y feedback (optional local testing only) |

## API workflow

1. Call `register_bot/1` with the bot name.
2. Save the returned bot ID and cookie securely.
3. Call `create_game/3` using the bot ID, cookie, and overwrite option.
4. Receive a guess from Shanmukha and call `submit_guess/2`.
5. Pass the API response to `process_feedback/1`.
6. Return the validated R/G/Y feedback to Shanmukha.

**Feedback meanings:** `G` = correct letter in the correct position; `Y` = correct letter in the wrong position; `R` = letter not present in the answer.
