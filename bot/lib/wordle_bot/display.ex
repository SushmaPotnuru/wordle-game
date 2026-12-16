defmodule WordleBot.Display do
  def show(report) do
    IO.puts("\n========== WORDLE BOT REPORT ==========")

    IO.puts("Total games: #{report.total_games}")
    IO.puts("Completed games: #{report.completed_games}")
    IO.puts("Wins: #{report.wins}")
    IO.puts("Losses: #{report.losses}")
    IO.puts("Technical errors: #{report.errors}")
    IO.puts("Win percentage: #{report.win_percentage}%")

    IO.puts("\nAttempt-wise wins:")

    Enum.each(report.attempt_wise_wins, fn {attempt, count} ->
      IO.puts("#{attempt} attempt(s): #{count} wins")
    end)

    IO.puts("=======================================\n")
  end
end
