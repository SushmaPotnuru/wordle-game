
defmodule GameState do
  @state_key {__MODULE__, :game_candidates}

  def store_candidates(game_id, candidates) do
    games = :persistent_term.get(@state_key, %{})

    updated_games =
      Map.put(games, game_id, candidates)

    :persistent_term.put(@state_key, updated_games)

    :ok
  end

  def get_candidates(game_id) do
    games = :persistent_term.get(@state_key, %{})

    case Map.fetch(games, game_id) do
      {:ok, candidates} ->
        {:ok, candidates}

      :error ->
        {:error, :game_not_found}
    end
  end

  def delete_game(game_id) do
    games = :persistent_term.get(@state_key, %{})

    updated_games =
      Map.delete(games, game_id)

    :persistent_term.put(@state_key, updated_games)

    :ok
  end
end
