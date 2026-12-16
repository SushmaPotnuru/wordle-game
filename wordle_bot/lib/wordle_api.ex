defmodule WordleAPI do
  @base_url "https://wordle-api.we4shakthi.in"

  # 1. Register the bot
  def register_bot(name) do
    url = "#{@base_url}/game/register"

    body = %{
      "mode" => "wordle",
      "name" => name
    }

    case Req.post(url, json: body) do
      {:ok, response} when response.status in 200..299 ->
        case response.body do
          %{"id" => id} ->
            cookie = extract_cookie(response)
            {:ok, {id, cookie}}

          _ ->
            {:error, "Registration response does not contain an ID"}
        end

      {:ok, response} ->
        {:error, response.body}

      {:error, reason} ->
        {:error, reason}
    end
  end

  # 2. Create a new game
  def create_game(bot_id, cookie, overwrite) do
    url = "#{@base_url}/game/create"

    body = %{
      "id" => bot_id,
      "overwrite" => overwrite
    }

    case Req.post(url, json: body, headers: [{"cookie", cookie}]) do
      {:ok, response} when response.status in 200..299 ->
        updated_cookie = extract_cookie(response)
        final_cookie = if updated_cookie == "", do: cookie, else: updated_cookie
        {:ok, final_cookie}

      {:ok, response} ->
        {:error, response.body}

      {:error, reason} ->
        {:error, reason}
    end
  end

  # 3. Submit a guess
  def submit_guess(bot_id, guess, cookie) do
    guess = String.downcase(String.trim(guess))

    if Regex.match?(~r/^[a-z]{5}$/, guess) do
      url = "#{@base_url}/game/guess"

      body = %{
        "id" => bot_id,
        "guess" => guess
      }

      case Req.post(url, json: body, headers: [{"cookie", cookie}]) do
        {:ok, response} when response.status == 200 ->
          process_feedback(response.body)

        {:ok, response} ->
          {:error, response.body}

        {:error, reason} ->
          {:error, reason}
      end
    else
      {:error, "Guess must contain exactly five letters"}
    end
  end

  # 4. Extract and validate server feedback
  def process_feedback(response) do
    case response do
      %{"feedback" => feedback} when is_binary(feedback) ->
        feedback = String.upcase(feedback)

        if Regex.match?(~r/^[RGY]{5}$/, feedback) do
          {:ok, feedback}
        else
          {:error, "Invalid feedback received"}
        end

      _ ->
        {:error, "Feedback not found in server response"}
    end
  end

  # 5. Compare words locally (for testing only)
  def compare_words(secret_word, guess) do
    secret = String.graphemes(String.downcase(secret_word))
    guess = String.graphemes(String.downcase(guess))

    if length(secret) != 5 or length(guess) != 5 do
      {:error, "Both words must contain five letters"}
    else
      greens =
        Enum.zip(secret, guess)
        |> Enum.map(fn {s, g} ->
          if s == g, do: "G", else: nil
        end)

      remaining =
        Enum.zip(secret, greens)
        |> Enum.reduce(%{}, fn {letter, mark}, acc ->
          if mark == nil do
            Map.update(acc, letter, 1, &(&1 + 1))
          else
            acc
          end
        end)

      {feedback, _counts} =
        Enum.zip(guess, greens)
        |> Enum.map_reduce(remaining, fn {letter, mark}, counts ->
          cond do
            mark == "G" ->
              {"G", counts}

            Map.get(counts, letter, 0) > 0 ->
              {"Y", Map.update!(counts, letter, &(&1 - 1))}

            true ->
              {"R", counts}
          end
        end)

      {:ok, Enum.join(feedback)}
    end
  end

  # Private helper to extract Set-Cookie header from response
  defp extract_cookie(response) do
    response.headers
    |> Enum.filter(fn {k, _v} -> String.downcase(k) == "set-cookie" end)
    |> Enum.flat_map(fn {_k, v} ->
      List.wrap(v)
      |> Enum.map(fn cookie_str -> cookie_str |> String.split(";") |> List.first() end)
    end)
    |> Enum.join("; ")
  end
end
