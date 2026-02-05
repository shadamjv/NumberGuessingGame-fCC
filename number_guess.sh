#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=guessing_game -t --no-align -c"
NUMBER=$[1 + $RANDOM % 1000]
COUNT=1

echo Enter your username:
read USERNAME

CHECK_USERNAME=$($PSQL "SELECT * FROM leaderboard WHERE name='$USERNAME'" | sed 's/|/ /g')
if [[ -z $CHECK_USERNAME ]]
then
  echo Welcome, $USERNAME! It looks like this is your first time here.
  NEW_PLAYER=$($PSQL "INSERT INTO leaderboard(name, games_played, best_game) VALUES('$USERNAME', 0, -1)")
else
  read ID USERNAME GAMES_PLAYED BEST_GAME <<< $CHECK_USERNAME
  echo Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.
fi

echo Guess the secret number between 1 and 1000:
read INPUT_USER

while [[ ! $INPUT_USER -eq $NUMBER ]]
do
  if [[ $INPUT_USER =~ ^[0-9]+$ ]]
  then  
    if [[ $INPUT_USER -gt $NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  else
    echo "That is not an integer, guess again:"
  fi

  COUNT=$[ $COUNT + 1 ]
  read INPUT_USER
done

echo "You guessed it in $COUNT tries. The secret number was $NUMBER. Nice job!"
GAMES_PLAYED=$[ $GAMES_PLAYED + 1 ]
if [[ $COUNT -gt $BEST_GAMES || $BEST_GAMES=-1 ]]
then
  BEST_GAMES=$COUNT
fi

INPUT_RECORDS=$($PSQL "UPDATE leaderboard SET games_played=$GAMES_PLAYED, best_game=$BEST_GAMES WHERE name='$USERNAME'")
