/// The result of a challenge, from one player's side.
enum ChallengeOutcome { win, loss, draw }

/// Compares my score with the other player's score.
ChallengeOutcome compareScores(int mine, int theirs) {
  if (mine > theirs) return ChallengeOutcome.win;
  if (mine < theirs) return ChallengeOutcome.loss;
  return ChallengeOutcome.draw;
}
