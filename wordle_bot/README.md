
Wordle Bot – Execution and Demonstration Guide
This guide explains how to execute your Elixir project, test your functions, and demonstrate your API integration work to your team.

1. Open the project
Open the terminal and navigate to your project folder:

cd ~/wiselab-project-21/wordle_bot

Set the Erlang and Elixir paths if they are not already set:

export PATH="$HOME/.elixir-install/installs/otp/25.3.2.21/bin:$HOME/.elixir-install/installs/elixir/1.15.8-otp-25/bin:$PATH"

2. Fetch dependencies and compile
Execute these commands one by one:

mix deps.get
mix compile

If compilation succeeds, start the interactive Elixir shell:

iex -S mix

You should see something similar to:

Interactive Elixir (1.15.8) - press Ctrl+C to exit
iex(1)>
Now you can execute your functions.

3. Demonstrate your functions
A. Registration function
Execute:

WordleAPI.register_bot("Pravallika")
What happens internally?

The function sends a POST request to:

https://wordle-api.we4shakthi.in/register
The request contains this JSON body:

{
  "mode": "wordle",
  "name": "Pravallika"
}

The function uses:

Req.post(url, json: body)
If registration succeeds, the server should return an ID, and your function should produce:

{:ok, bot_id}
Important: Registration issue

During our previous testing, both the Elixir request and the direct curl request returned:

HTTP 404 Not Found
This means:

Your function is designed to send the POST request.

The request reached the server.

The server returned a 404 response.

Successful registration has not yet been verified.

You should ask your instructor to confirm whether the registration endpoint or server deployment has changed.

B. Feedback processing function
Execute:

WordleAPI.process_feedback(%{"feedback" => "GRYRG"})
Expected output:

{:ok, "GRYRG"}
Explanation:

The server returns feedback using these letters:

Letter

Meaning

G

Correct letter in the correct position

Y

Correct letter in the wrong position

R

Letter is not present in the word

Your function extracts the feedback and validates that it contains exactly five valid characters.

C. Local word comparison function
Execute:

WordleAPI.compare_words("apple", "ample")
This function compares two words locally and generates R/G/Y feedback.

Important: This function is only for local testing when the secret word is known. During the actual game, the server owns the secret word, compares the submitted guess, and returns feedback to your bot.

D. Invalid guess validation
Execute:

WordleAPI.submit_guess("test_id", "abc")
Expected output:

{:error, "Guess must contain exactly five letters"}
Explanation:

A Wordle guess must contain exactly five alphabetic characters.

Your function validates the guess before sending the POST request to the server.

4. How to demonstrate your work to your team
Follow this order during your demonstration:

Open lib/wordle_api.ex.

Explain the functions you implemented.

Run mix compile to demonstrate successful compilation.

Start the project using iex -S mix.

Demonstrate feedback processing.

Demonstrate local word comparison.

Demonstrate invalid guess validation.

Demonstrate the registration POST request.

Explain the HTTP 404 issue and show the response.

5. How to exit the Elixir shell
Press:

Ctrl + C
If a confirmation prompt appears, press:

a