# Guess Generator – `next_guess_generator/3`

## 1. Purpose

The `next_guess_generator/3` function is responsible for generating guesses for the Wordle game.

It maintains a separate list of possible candidate words for each game, filters the candidates based on the feedback received from the previous guess, and selects a random word from the remaining candidates as the next guess.

The function is called by Shanmukha's `process_feedback` function.

## 2. Function Signature

```elixir
NagaSri.next_guess_generator(game_id, previous_guess, feedback)
```

### Parameters

| Parameter | Description |
|---|---|
| `game_id` | Unique identifier of the current game. Used to maintain separate candidate lists for different games. |
| `previous_guess` | The word guessed in the previous attempt. It is `nil` for the first guess. |
| `feedback` | Feedback received for the previous guess, indicating which letters are Green (G), Yellow (Y), or Red (R). |

### Feedback Format

Feedback is represented as a map containing three keys:

```elixir
%{
  g: [{"a", 2}],
  y: [{"r", 1}, {"e", 4}],
  r: [{"c", 0}, {"n", 3}]
}
```

- `g` – Green: The letter is present in the target word and is in the correct position.
- `y` – Yellow: The letter is present in the target word but is in the wrong position.
- `r` – Red: The letter does not have an available matching occurrence in the target word.

Positions are zero-indexed, ranging from `0` to `4`.

For the first guess, the function receives:

```elixir
NagaSri.next_guess_generator(game_id, nil, %{g: [], y: [], r: []})
```

## 3. Function Responsibilities

The function performs the following tasks:

1. **Initialize candidates:** When a new game starts, read the original dictionary file (`.txt`) and initialize the candidate list for that game.

2. **Generate the first guess:** Select a random word from the dictionary for the first attempt.

3. **Receive feedback:** For subsequent attempts, receive the previous guess and its G/Y/R feedback.

4. **Filter candidates:** Compare the previous guess and feedback against each candidate word. Remove words that do not satisfy the feedback conditions.

5. **Generate the next guess:** Randomly select a word from the remaining candidate words.

6. **Maintain game-specific state:** Store the updated candidate list using the `game_id`, so that multiple games can maintain independent candidate lists.

7. **Handle empty candidates:** If no candidates remain after filtering, return an appropriate error.

## 4. Filtering Logic

Every candidate word must satisfy all the feedback conditions.

### Green (G)

- The candidate must contain the same letter at the specified position.

### Yellow (Y)

- The candidate must contain the specified letter.
- The letter must not be at the position where it was guessed.

### Red (R)

- The candidate must not contain an additional unmatched occurrence of that letter.
- Red feedback must be handled carefully when a guessed word contains repeated letters.

### Repeated Letter Handling

Repeated letters must be handled using Wordle's duplicate-letter rules.

For example, if the target contains only one occurrence of a particular letter but the guess contains that letter twice, only one occurrence can receive Green or Yellow feedback. The other occurrence must receive Red feedback.

The filtering logic must account for the total number of occurrences of each letter, not just whether a letter exists in the candidate word.

## 5. Return Values

The function returns one of the following:

### Successful guess

```elixir
{:ok, "crane"}
```

Returns the generated five-letter guess.

### No candidates remaining

```elixir
{:error, :no_candidates}
```

Returned when no candidate words satisfy the received feedback.

## 6. Internal Helper Functions

The following helper functions can be used to organize the implementation:

| Function | Responsibility |
|---|---|
| `load_words/0` | Reads words from the dictionary file. |
| `filter_candidates/3` | Filters candidate words using the previous guess and feedback. |
| `score_guess/2` | Calculates the G/Y/R feedback for a guess against a candidate word, including repeated-letter handling. |
| `generate_first_guess/1` | Selects the first random guess for a game. |
| `generate_next_guess/1` | Selects a random word from the remaining candidates. |

These are internal helper functions. The main function exposed to Shanmukha is `next_guess_generator/3`.

## 7. Interaction With Shanmukha

Shanmukha is responsible for coordinating the game and obtaining feedback from the API.

The interaction is:

1. Shanmukha starts a game and calls `next_guess_generator/3` with `nil` and empty feedback.
2. The function returns the first guess.
3. Shanmukha sends the guess to the API and receives feedback.
4. Shanmukha calls `next_guess_generator/3` again with the game ID, previous guess, and feedback.
5. The function filters the candidates and returns the next guess.
6. This process continues until the game is solved or no valid candidates remain.

```elixir
# First guess
NagaSri.next_guess_generator(game_id, nil, %{g: [], y: [], r: []})

# Subsequent guess
NagaSri.next_guess_generator(game_id, previous_guess, feedback)
```

## 8. Scope and Responsibilities

The `next_guess_generator/3` function is responsible only for maintaining candidate words, filtering them, and generating guesses.

It does not:

- Register the bot with the API.
- Create or manage games through API requests.
- Communicate directly with the Wordle API.
- Calculate the final game statistics.
- Decide when the game is completed.

These responsibilities are handled by the other team members.

**Main objective:** Generate valid guesses by continuously narrowing down the dictionary using the feedback received after every attempt.
