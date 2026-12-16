# Game Coordinator – Shanmukha's Responsibilities

## Overview

Shanmukha is the coordinator of the entire Wordle bot. Two files are owned by Shanmukha:

1. `app.ex` – Entry point. Handles bot registration and kicks off the 1,000-game experiment.
2. `game_coordinator.ex` – Runs one complete game. Manages the guess cycle, formats feedback, and reports the result.

---

## File 1: `app.ex`

### Purpose

This is the starting point of the entire program. It does two things and nothing else:

1. Registers the bot with the Wordle API via Pravallika.
2. Hands off to Sushma to run the 1,000-game experiment.

### Flow

```
1. Call Pravallika.register_bot(bot_name)
        → returns {bot_id, cookie}

2. Call Pravallika.create_game(bot_id, cookie, true)
        → returns success or error

3. If successful, call Sushma's function to start the 1,000-game loop
        → passes bot_id and cookie so each game can be played

4. If registration or game creation fails, stop and report the error
```

### What app.ex does NOT do

- No guessing logic
- No feedback processing
- No statistics

---

## File 2: `game_coordinator.ex`

### Purpose

Runs one complete Wordle game. Called by Sushma 1,000 times. Manages the full guess cycle of up to 6 attempts and reports the outcome back to Sushma.

### Function Signature

```elixir
GameCoordinator.play_game(game_id, bot_id)
```

| Parameter | Description |
|---|---|
| `game_id` | Unique identifier for this game. Passed to Naga Sri to maintain her candidate list per game. |
| `bot_id` | The registered bot ID. Passed to Pravallika for submitting guesses. |

### Return Values

```elixir
{:ok, attempts}      # Game won. attempts is the number of guesses it took (1 to 6).
{:error, :failed}    # Game lost. All 6 guesses used with no GGGGG.
```

---

## Game Loop Flow (One Game)

### Iteration 1 – First Guess

```elixir
# Call Naga Sri with nil and empty feedback
NagaSri.next_guess_generator(game_id, nil, %{g: [], y: [], r: []})
→ {:ok, word}

# Submit the guess to Pravallika
Pravallika.submit_guess(bot_id, word)
→ raw server response

# Get the feedback string
Pravallika.process_feedback(raw_response)
→ "GYRRY"

# If "GGGGG" → return {:ok, 1}
```

### Iterations 2 to 6 – Subsequent Guesses

```elixir
# Build the feedback map from the previous word and the feedback string
# Example: previous word = "crane", feedback string = "RGYGR"
#
# c → R → {"c", 0}  goes into r list
# r → G → {"r", 1}  goes into g list
# a → Y → {"a", 2}  goes into y list
# n → G → {"n", 3}  goes into g list
# e → R → {"e", 4}  goes into r list
#
# Result:
# %{
#   g: [{"r", 1}, {"n", 3}],
#   y: [{"a", 2}],
#   r: [{"c", 0}, {"e", 4}]
# }

# Call Naga Sri with the previous word and feedback map
NagaSri.next_guess_generator(game_id, previous_word, feedback_map)
→ {:ok, next_word} or {:error, :no_candidates}

# Submit the guess to Pravallika
Pravallika.submit_guess(bot_id, next_word)
→ raw server response

# Get the feedback string
Pravallika.process_feedback(raw_response)
→ "GGGGG" or another feedback string

# If "GGGGG" → return {:ok, attempt_number}
# If attempt 6 done and still no "GGGGG" → return {:error, :failed}
```

---

## Feedback Map Format

The feedback map is built by Shanmukha by zipping the previous word's letters with their positions and the feedback string characters.

```elixir
%{
  g: [{"letter", position}],   # correct letter, correct position
  y: [{"letter", position}],   # correct letter, wrong position
  r: [{"letter", position}]    # letter not in the word at this position
}
```

Positions are zero-indexed (0 to 4).

---

## What game_coordinator.ex does NOT do

- Does not filter the word list — that is Naga Sri's job
- Does not make raw HTTP calls — that is Pravallika's job
- Does not run the 1,000-game loop — that is Sushma's job
- Does not generate statistics — that is Sushma's job

---

## Interaction Summary

```
app.ex
  │
  ├─→ Pravallika.register_bot(bot_name)            → {bot_id, cookie}
  ├─→ Pravallika.create_game(bot_id, cookie, true) → success/error
  └─→ Sushma.run_experiment(bot_id, cookie)

Sushma calls GameCoordinator.play_game(game_id, bot_id) × 1000
  │
  ├─→ NagaSri.next_guess_generator(game_id, nil, %{g: [], y: [], r: []})   → {:ok, word}
  ├─→ Pravallika.submit_guess(bot_id, word)                                 → raw response
  ├─→ Pravallika.process_feedback(raw_response)                             → "GYRRY"
  ├─→ [build feedback map — Shanmukha's logic]
  ├─→ NagaSri.next_guess_generator(game_id, prev_word, feedback_map)        → {:ok, word}
  ├─→ ... repeat up to 6 times
  └─→ return {:ok, attempts} or {:error, :failed} to Sushma
```

---

## Dependencies

| Team Member | Function Used | Called From |
|---|---|---|
| Pravallika | `register_bot/1` | `app.ex` |
| Pravallika | `create_game/3` | `app.ex` |
| Pravallika | `submit_guess/2` | `game_coordinator.ex` |
| Pravallika | `process_feedback/1` | `game_coordinator.ex` |
| Naga Sri | `next_guess_generator/3` | `game_coordinator.ex` |
| Sushma | `run_experiment/2` | `app.ex` |
| Sushma | receives `{:ok, n}` or `{:error, :failed}` | `game_coordinator.ex` |
