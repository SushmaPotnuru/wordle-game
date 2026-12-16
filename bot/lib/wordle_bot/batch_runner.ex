defmodule WordleBot.BatchRunner do
  alias WordleBot.Stats

  def run(total_games \\ 1000, game_fun \\ &WordleBot.Coordinator.play_game/0) do
    initial_stats = Stats.new()

    final_stats =
      Enum.reduce(1..total_games, initial_stats, fn game_number, stats ->
        IO.puts("Playing game #{game_number}/#{total_games}")

        result = game_fun.()
        Stats.record_result(stats, result)
      end)

    final_stats
  end
end
