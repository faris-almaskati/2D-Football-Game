class gameTimer // start of gameTimer class
{
  // data members
  private long startTime;
  private final long duration = 60000; // fixed value of 1 minute in ms

  // methods
  public void start() {
    startTime = System.currentTimeMillis(); // capture the start time in milliseconds
  }

  public boolean isFinished() {
    return System.currentTimeMillis() - startTime >= duration;
  }

  public long getRemaining() { // getter method
    long elapsed = System.currentTimeMillis() - startTime; // time passed
    long remaining = duration - elapsed; // time left
    return remaining < 0 ? 0 : remaining;
  }
}
