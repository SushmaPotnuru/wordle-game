
defmodule Dictionary do
  @dictionary_path Path.expand("../words.txt", __DIR__)

  def load_words do
    case File.read(@dictionary_path) do
      {:ok, contents} ->
        words =
          contents
          |> String.split(~r/\s+/, trim: true)
          |> Enum.map(&String.downcase/1)
          |> Enum.filter(fn word ->
            String.match?(word, ~r/^[a-z]{5}$/)
          end)
          |> Enum.uniq()

        if words == [] do
          {:error, :empty_dictionary}
        else
          {:ok, words}
        end

      {:error, _reason} ->
        {:error, :dictionary_not_found}
    end
  end
end
