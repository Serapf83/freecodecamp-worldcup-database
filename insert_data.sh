#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE TABLE games, teams RESTART IDENTITY;")

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT W_GOALS O_GOALS
do
  if [[ $YEAR != "year" ]]
  then
    for TEAM in "$WINNER" "$OPPONENT"; do
      CHECK=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM';")
      if [[ -z $CHECK ]]
      then
        INSERT_TEAMS=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM');")
      fi
    done

    W_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'";)
    O_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'";)
    INSERT_DATA=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $W_ID, $O_ID, $W_GOALS, $O_GOALS);")
  fi
done
