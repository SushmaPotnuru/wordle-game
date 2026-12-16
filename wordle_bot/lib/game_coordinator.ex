defmodule GameCoordinator do

  @max_guesses 6

  def play_game(game_id, bot_id, cookie) do
    run_guess_cycle(game_id, bot_id, cookie, nil, %{g: [], y: [], r: []}, 1)
  end

  defp run_guess_cycle(_game_id, _bot_id, _cookie, _prev_word, _feedback, attempt)
       when attempt > @max_guesses do
    {:ok, %{status: :lost}}
  end

  defp run_guess_cycle(game_id, bot_id, cookie, prev_word, feedback, attempt) do
    with {:ok, guess} <- GuessGenerator.next_guess_generator(game_id, prev_word, feedback),
         {:ok, feedback_string} <- WordleAPI.submit_guess(bot_id, guess, cookie) do

      if feedback_string == "GGGGG" do
        {:ok, %{status: :won, attempts: attempt}}
      else
        new_feedback = build_feedback_map(guess, feedback_string)
        run_guess_cycle(game_id, bot_id, cookie, guess, new_feedback, attempt + 1)
      end

    else
      {:error, reason} -> {:error, reason}
    end
  end

  defp build_feedback_map(guess, feedback_string) do
    letters = String.graphemes(guess)
    signals = String.graphemes(feedback_string)

    Enum.zip(letters, signals)
    |> Enum.with_index()
    |> Enum.reduce(%{g: [], y: [], r: []}, fn {{letter, signal}, position}, acc ->
      case signal do
        "G" -> Map.update!(acc, :g, &(&1 ++ [{letter, position}]))
        "Y" -> Map.update!(acc, :y, &(&1 ++ [{letter, position}]))
        "R" -> Map.update!(acc, :r, &(&1 ++ [{letter, position}]))
      end
    end)
  end

end
