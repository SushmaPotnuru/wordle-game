defmodule WordleBot.Stats do
  def new do
    %{
      total_games: 0,
      wins: 0,
      losses: 0,
      errors: 0,
      attempts: %{
        1 => 0,
        2 => 0,
        3 => 0,
        4 => 0,
        5 => 0,
        6 => 0
      }
    }
  end

  def record_result(stats, {:ok, %{status: :won, attempts: attempts}})
      when attempts in 1..6 do
    %{
      stats
      | total_games: stats.total_games + 1,
        wins: stats.wins + 1,
        attempts: Map.update!(stats.attempts, attempts, &(&1 + 1))
    }
  end

  def record_result(stats, {:ok, %{status: :lost}}) do
    %{stats | total_games: stats.total_games + 1, losses: stats.losses + 1}
  end

  def record_result(stats, {:error, _reason}) do
    %{stats | errors: stats.errors + 1}
  end
end
