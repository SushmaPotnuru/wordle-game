defmodule App do

  def main do
    with {:ok, bot_id} <- WordleAPI.register_bot("WordleBot") do

      game_fun_with_index =
        fn game_number ->
          fn ->
            case WordleAPI.create_game(bot_id, nil, true) do
              {:ok, _response} ->
                game_id = "#{bot_id}_#{game_number}"
                GameCoordinator.play_game(game_id, bot_id)

              {:error, reason} ->
                {:error, reason}
            end
          end
        end

      stats =
        Enum.reduce(1..1000, WordleBot.Stats.new(), fn game_number, stats ->
          IO.puts("Playing game #{game_number}/1000")
          result = game_fun_with_index.(game_number).()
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
