
defmodule FeedbackFilter do

  def filter_candidates(candidates, previous_guess, feedback) do
    expected_feedback = normalize_feedback(feedback)

    Enum.filter(candidates, fn candidate ->
      actual_feedback =
        score_guess(previous_guess, candidate)
        |> normalize_feedback()

      actual_feedback == expected_feedback
    end)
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
              updated =
                Map.update!(
                  current_feedback,
                  :g,
                  &(&1 ++ [{letter, index}])
                )

              {updated, counts}

            Map.get(counts, letter, 0) > 0 ->
              updated =
                Map.update!(
                  current_feedback,
                  :y,
                  &(&1 ++ [{letter, index}])
                )

              new_counts =
                Map.update!(counts, letter, &(&1 - 1))

              {updated, new_counts}

            true ->
              updated =
                Map.update!(
                  current_feedback,
                  :r,
                  &(&1 ++ [{letter, index}])
                )

              {updated, counts}
          end
        end
      )

    result
  end

  defp normalize_feedback(feedback) do
    Map.new([:g, :y, :r], fn color ->
      entries =
        Map.get(feedback, color, [])
        |> Enum.map(fn {letter, position} ->
          {to_string(letter), position}
        end)
        |> MapSet.new()

      {color, entries}
    end)
  end
end
