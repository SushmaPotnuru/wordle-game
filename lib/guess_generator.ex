
defmodule GuessGenerator do

  def next_guess_generator(game_id, nil, _feedback) do
    case Dictionary.load_words() do
      {:ok, words} ->
        GameState.store_candidates(game_id, words)
        generate_and_process(game_id, nil, words)

      error ->
        error
    end
  end

  def next_guess_generator(game_id, previous_guess, feedback) do
    case GameState.get_candidates(game_id) do
      {:ok, candidates} ->
        filtered =
          FeedbackFilter.filter_candidates(
            candidates,
            previous_guess,
            feedback
          )

        GameState.store_candidates(game_id, filtered)

        generate_and_process(game_id, previous_guess, filtered)

      error ->
        error
    end
  end

  defp generate_and_process(_game_id, _previous_guess, []) do
    {:error, :no_candidates}
  end

  defp generate_and_process(_game_id, _previous_guess, candidates) do
    guess = Enum.random(candidates)

    feedback = GameCoordinator.process_feedback(guess)

    {:ok, guess, feedback}
  end
end
