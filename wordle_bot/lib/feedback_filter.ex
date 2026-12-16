defmodule FeedbackFilter do

  def filter_candidates(candidates, previous_guess, feedback) do
    Enum.filter(candidates, fn candidate ->
      satisfies_feedback?(candidate, previous_guess, feedback)
    end)
  end

  defp satisfies_feedback?(candidate, guess, feedback) do
    candidate_chars = String.graphemes(candidate)
    guess_chars = String.graphemes(guess)

    greens_ok? =
      Enum.all?(feedback.g, fn {letter, position} ->
        Enum.at(candidate_chars, position) == letter
      end)

    yellows_ok? =
      Enum.all?(feedback.y, fn {letter, position} ->
        Enum.member?(candidate_chars, letter) and
          Enum.at(candidate_chars, position) != letter
      end)

    reds_ok? =
      Enum.all?(feedback.r, fn {letter, position} ->
        green_count =
          Enum.count(feedback.g, fn {l, _p} -> l == letter end)

        yellow_count =
          Enum.count(feedback.y, fn {l, _p} -> l == letter end)

        allowed_count = green_count + yellow_count

        candidate_count =
          Enum.count(candidate_chars, fn c -> c == letter end)

        guess_count =
          Enum.count(guess_chars, fn c -> c == letter end)

        _ = position

        if allowed_count == 0 do
          candidate_count == 0
        else
          candidate_count <= allowed_count and
            candidate_count < guess_count
        end
      end)

    greens_ok? and yellows_ok? and reds_ok?
  end

  def score_guess(guess, target) do
    guess_chars = String.graphemes(guess)
    target_chars = String.graphemes(target)

    green_positions =
      guess_chars
      |> Enum.with_index()
      |> Enum.filter(fn {letter, index} ->
        Enum.at(target_chars, index) == letter
      end)
      |> Enum.map(fn {_letter, index} -> index end)
      |> MapSet.new()

    remaining_counts =
      target_chars
      |> Enum.with_index()
      |> Enum.reject(fn {_letter, index} ->
        MapSet.member?(green_positions, index)
      end)
      |> Enum.reduce(%{}, fn {letter, _index}, counts ->
        Map.update(counts, letter, 1, &(&1 + 1))
      end)

    {result, _counts} =
      guess_chars
      |> Enum.with_index()
      |> Enum.reduce(
        {%{g: [], y: [], r: []}, remaining_counts},
        fn {letter, index}, {current_feedback, counts} ->
          cond do
            MapSet.member?(green_positions, index) ->
              updated = Map.update!(current_feedback, :g, &(&1 ++ [{letter, index}]))
              {updated, counts}

            Map.get(counts, letter, 0) > 0 ->
              updated = Map.update!(current_feedback, :y, &(&1 ++ [{letter, index}]))
              new_counts = Map.update!(counts, letter, &(&1 - 1))
              {updated, new_counts}

            true ->
              updated = Map.update!(current_feedback, :r, &(&1 ++ [{letter, index}]))
              {updated, counts}
          end
        end
      )

    result
  end

end
