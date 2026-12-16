# Sushma – Files and Functions

## 1. `batch_runner.ex`
**Module:** `WordleBot.BatchRunner`

Functions:
- `run/0`
- `run/1`
- `run/2`

Purpose: Executes the 1000-game loop and collects results from the coordinator.

## 2. `stats.ex`
**Module:** `WordleBot.Stats`

Functions:
- `new/0`
- `record_result/2`

Purpose: Initializes and updates statistics for wins, losses, errors, and attempt-wise wins.

## 3. `report.ex`
**Module:** `WordleBot.Report`

Functions:
- `generate/1`

Purpose: Generates the final report and calculates the win percentage.

## 4. `display.ex`
**Module:** `WordleBot.Display`

Functions:
- `show/1`

Purpose: Displays the final statistics report.

## Coordinator Function Used (Temporary)

```elixir
WordleBot.Coordinator.play_game/0
```

This is a temporary function name used in `batch_runner.ex`. It needs to be aligned with Shanmukha's final coordinator function.
