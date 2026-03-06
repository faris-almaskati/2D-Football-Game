class scoreTracker  // start of scoreTracker class
{
  // data members
  private int goals = 0;
  private int saves = 0;
  String scoreFile = "scores.txt"; // file name for storing scores - goalie saves leaderboard

  // methods
  public void addGoal() {
    goals = goals + 3; // each goal counts as 3 points - for more difficulty
  }
  public void addSave() {
    saves++; // each save counts as 1 point
  }

  public int getGoals() {
    return goals; // getter method
  }
  public int getSaves() {
    return saves; // getter method
  }
  void saveScore(int newScore) {
    String[] lines = null;
    try {
      lines = loadStrings(scoreFile); // load scores
    }
    catch (Exception e) {
      // file not found yet
    }

    int[] scores;
    if (lines == null) {
      scores = new int[0]; // start fresh
    } else {
      scores = new int[lines.length];
      for (int i = 0; i < lines.length; i++) {
        try {
          scores[i] = Integer.valueOf(lines[i]); // safe parse
        }
        catch (Exception e) {
          scores[i] = 0; // fallback if bad data
        }
      }
    }

    scores = append(scores, newScore); // insert a new score
    java.util.Arrays.sort(scores); // sort the scores from highest to lowest

    // reverse the order for descending
    int[] sortedScores = new int[scores.length];
    for (int i = 0; i < scores.length; i++) {
      sortedScores[i] = scores[scores.length - 1 - i];
    }

    int limit = min(5, sortedScores.length); // keep only top 5 saves
    String[] outputLines = new String[limit];
    for (int i = 0; i < limit; i++) {
      outputLines[i] = str(sortedScores[i]);    // convert back to String array
    }

    saveStrings(scoreFile, outputLines); // save to file
  }
  void displayScores() {
    String[] lines = loadStrings(scoreFile);
    text("Leaderboard:", width/2, 20);
    int limit = min(5, lines.length); // only display top 5 saves
    for (int i = 0; i < limit; i++) {
      textSize(18);
      text((i+1) + ") " + lines[i] + " saves", width/2, 50 + i*20);
    }
  }
}
