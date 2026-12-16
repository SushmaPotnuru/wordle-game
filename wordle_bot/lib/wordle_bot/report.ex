defmodule WordleBot.Report do
  def generate(stats) do
    completed = stats.wins + stats.losses

    win_percentage =
      if completed == 0 do
        0.0
      else
        stats.wins / completed * 100
      end

    %{
      total_games: stats.total_games,
      completed_games: completed,
      wins: stats.wins,
      losses: stats.losses,
      errors: stats.errors,
      win_percentage: Float.round(win_percentage, 2),
      attempt_wise_wins: stats.attempts
    }
  end
end
