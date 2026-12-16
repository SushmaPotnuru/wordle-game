defmodule App do

  def main do
    with {:ok, {bot_id, cookie}} <- WordleAPI.register_bot("WordleBot") do

      stats =
        Enum.reduce(1..20, WordleBot.Stats.new(), fn game_number, stats ->
          IO.puts("Playing game #{game_number}/20")

          result =
            case WordleAPI.create_game(bot_id, cookie, true) do
              {:ok, game_cookie} ->
                game_id = "#{bot_id}_#{game_number}"
                GameCoordinator.play_game(game_id, bot_id, game_cookie)

              {:error, reason} ->
                {:error, reason}
            end

          WordleBot.Stats.record_result(stats, result)
        end)

      report = WordleBot.Report.generate(stats)
      WordleBot.Display.show(report)

    else
      {:error, reason} ->
        IO.puts("Failed to register bot: #{inspect(reason)}")
    end
  end

end
