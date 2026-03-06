//global variables
ArrayList<Enemy> enemies = new ArrayList<Enemy>(); // enemy array list
ArrayList<Explosion> explosions = new ArrayList<>(); // explosions array list
PImage[] explosionFrames = new PImage[6]; // array of explosion frames
Goal footballGoal;
Keeper goalKeeper;
gameTimer timer; // declare timer object
scoreTracker tracker; // declare tracker object
PImage soccerBall;
PImage spikeBall;
PImage netting;
PImage human_keeper;
PImage grass;
PGraphics bg;
int lastSpawnTime = 0;
boolean gameMode = false;
boolean resetGame = false;
boolean scoreSaved = false;
boolean showLeaderboard = false; // global flag
boolean freezeClick = false;
int clickX, clickY;
final int maxFootballs = 5; // fixed value of 5 footballs
final int spikeInterval = 15000;  // fixed value of 15 seconds in ms

void setup() //runs once at the start of the program
{
  size(600, 400); // set size of canvas

  // initialize timer and tracker objects
  timer = new gameTimer();
  tracker = new scoreTracker();
  timer.start();

  grass = loadImage("grass_bg.jpg"); // load the background image
  grass.resize(width, height); // fills the canvas (600x400)
  bg = createGraphics(width, height);
  bg.beginDraw(); // render background once into buffer
  bg.image(grass, 0, 0);
  bg.endDraw();

  soccerBall = loadImage("soccerBall.png");
  soccerBall.resize(30, 30); //resize the image

  spikeBall = loadImage("spike.PNG");
  spikeBall.resize(40, 40); //resize the image

  netting = loadImage("netting.PNG");
  footballGoal = new Goal(0, (height - 225) / 2, 67.5, 225, netting);

  human_keeper = loadImage("human_keeper.png");
  human_keeper.resize(50, 75); //resize the image
  goalKeeper = new Keeper(90, height/1.6, 40, human_keeper);

  for (int i = 0; i < explosionFrames.length; i++) {
    explosionFrames[i] = loadImage("explosion" + i + ".png");
    explosionFrames[i].resize(75, 100); // resize images
  }

  // spawn initial footballs
  for (int i = 0; i < maxFootballs; i++) {
    float startX = width - 40;
    float startY = (i+1) * (height / 6); // evenly spaced rows
    spawnFootball(startX, startY);
  }
}

void draw() //runs every 60th of a second
{
  if (freezeClick && gameMode) {
    for (int i = 0; i < enemies.size(); i++) {
      Enemy e = enemies.get(i);
      float d = dist(e.x, e.y, clickX, clickY);
      if (d < e.img.width) {
        e.frozen = true;
        e.freezeTimer = 120; // freeze goalie for 2 seconds (assuming 60fps → 120 frames)
      }
    }
    float goalieDist = dist(goalKeeper.x, goalKeeper.y, clickX, clickY);
    if (goalieDist < goalKeeper.img.width/1.5) {
      goalKeeper.changeLock();
    }
    freezeClick = false; // clear flag
  }

  if (resetGame) {
    enemies.clear();
    // respawn initial footballs
    for (int i = 0; i < maxFootballs; i++) {
      float startX = width - 40;
      float startY = (i+1) * (height / 6);
      spawnFootball(startX, startY);
    }
    resetGame = false; // clear flag
  }

  imageMode(CORNER); // draw background from top-left
  image(bg, 0, 0);  // draw background once per frame by reusing cached buffer - avoids reloading/resizing and prevents FPS issue

  // spawn 2 spikes every 15 seconds
  if (gameMode && millis() - lastSpawnTime > spikeInterval) {
    spawnSpikePairAtGoalie();
    lastSpawnTime = millis();
  }

  // update only when gameMode is true
  if (gameMode) {
    for (int i = 0; i < enemies.size(); i++) {
      Enemy e = enemies.get(i);
      e.move();
      e.checkGoal(footballGoal);
      e.checkGoalie(goalKeeper);
    }
  }

  // always draw, even if frozen
  for (int i = 0; i < enemies.size(); i++) {
    enemies.get(i).display();
  }

  int footballCount = 0;
  for (Enemy e : enemies) {
    if (e instanceof Football) footballCount++;
  }

  // cleanup inactive footballs after loop
  for (int i = enemies.size() - 1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    if (!e.active && e instanceof Football) {
      enemies.remove(i);
      footballCount--;

      // respawn new football only if there are less than 5 balls
      if (footballCount < maxFootballs) {
        float startX = width - 40;
        float startY = random(50, height - 50);
        spawnFootball(startX, startY);

        footballCount++;
      }
    }
  }

  // collisions between all enemies
  for (int i = 0; i < enemies.size(); i++) {
    Enemy e1 = enemies.get(i); // getter method
    for (int j = i+1; j < enemies.size(); j++) {
      Enemy e2 = enemies.get(j);
      e1.collision(e2);
    }
  }

  if (gameMode) { //when game has started
    goalKeeper.move();

    long remaining = timer.getRemaining(); // calling the getReamining method at the gameTimer class

    if (remaining < 0) remaining = 0; // clamp at zero

    int secondsLeft = (int)(remaining / 1000); // convert remaining milliseconds into whole seconds
    int minutesLeft = secondsLeft / 60; // calculate how many full minutes are left
    secondsLeft = secondsLeft % 60; // // reduce secondsLeft to the leftover seconds

    text("Time: " + nf(minutesLeft, 2) + ":" + nf(secondsLeft, 2), width-75, 20); // draw the countdown timer on screen in mm:ss
  }

  goalKeeper.display();
  footballGoal.display();

  // update and render explosions
  for (int i = explosions.size()-1; i >= 0; i--) {
    Explosion e = explosions.get(i);
    e.update();
    e.render();
    if (!e.isActive()) {
      explosions.remove(i);
    }
  }

  if (!gameMode && !timer.isFinished()) { //when game has not started and timer has finished
    text("Time: 01:00", width-75, 20); // static placeholder before the game starts
    fill(0, 150); // semi-transparent black
    rectMode(CENTER);
    rect(width/2, height/2, 300, 60);
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(40);
    fill(0); // shadow
    text("Click to start!", width/2+2, height/2+2);
    fill(255); // main text
    text("Click to start!", width/2, height/2);
  }
  if (timer.isFinished()) { // when timer has finished
    gameMode = false;

    // save score once
    if (!scoreSaved) {
      int finalScore = tracker.getSaves(); // or getGoals()
      tracker.saveScore(finalScore);
      scoreSaved = true;
      showLeaderboard = true;
    }

    text("Time: 00:00", width-75, 20); // static placeholder after the game ends
    fill(0, 150); // semi-transparent black
    rectMode(CENTER);
    rect(width/2, height/2, 300, 60);
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(40);
    fill(0); // shadow
    text("Times up!", width/2+2, height/2+2);
    fill(255); // main text
    text("Times up!", width/2, height/2);
    textSize(25);
    fill(255); // main text
    text("Click to restart!", width/2, height-20);

    // decide winner
    textSize(30);
    if (tracker.getGoals() > tracker.getSaves()) {
      fill(0); // shadow
      text("Keeper loses!", width/2+1.75, height/1.6+1.75);
      fill(255);
      text("Keeper loses!", width/2, height/1.6);
    } else if (tracker.getGoals() < tracker.getSaves()) {
      fill(0); // shadow
      text("Keeper wins!", width/2+1.75, height/1.6+1.75);
      fill(255);
      text("Keeper wins!", width/2, height/1.6);
    } else {
      fill(0); // shadow
      text("Tie!", width/2+1.75, height/1.6+1.75);
      fill(255);
      text("Tie!", width/2, height/1.6);
    }

    if (showLeaderboard) {
      tracker.displayScores(); // keep drawing leaderboard every frame
    }
  }
  textSize(25);
  fill(255);
  text("Goals: " + tracker.getGoals(), 50, 20);
  text("Saves: " + tracker.getSaves(), 50, 45);
  //println(frameRate); //frame rate
}

void mousePressed() { // when mouse is pressed
  clickX = mouseX;
  clickY = mouseY;

  if (!gameMode) {
    // start or restart
    resetGame = true;
    timer.start();
    tracker = new scoreTracker();
    gameMode = true;
    lastSpawnTime = millis();
    scoreSaved = false; // reset for new match
    showLeaderboard = false; // hide leaderboard until next end
    loop();

    // trigger goalie toggle immediately
    float goalieDist = dist(goalKeeper.x, goalKeeper.y, clickX, clickY);
    if (goalieDist < goalKeeper.img.width/1.5) {
      goalKeeper.changeLock();
    }
  } else {
    // freeze enemies/goalie
    freezeClick = true;
  }
}

void spawnFootball(float startX, float startY) { // football spawning helper method
  float goalCenterX = footballGoal.x + footballGoal.w / 2;
  float goalCenterY = footballGoal.y + footballGoal.h / 2;
  float dx = goalCenterX - startX;
  float dy = goalCenterY - startY;
  float magnitude = sqrt(dx*dx + dy*dy);
  dx /= magnitude;
  dy /= magnitude;
  float speed = random(5, 7);
  float randSpeedX = dx * speed;
  float randSpeedY = dy * speed;
  enemies.add(new Football(startX, startY, randSpeedX, randSpeedY, soccerBall));
}

void spawnSpikePairAtGoalie() {
  for (int i = 0; i < 2; i++) {
    float startX = width - 40;
    float startY = height/3 + i * (height/3); // spikes placed around the vertical middle, spaced apart

    // direction vector to goalie
    float dx = goalKeeper.x - startX;
    float dy = goalKeeper.y - startY;
    float magnitude = sqrt(dx*dx + dy*dy);
    dx /= magnitude;
    dy /= magnitude;

    float speed = random(5, 7); // random x and y speed
    float randSpeedX = dx * speed;
    float randSpeedY = dy * speed;

    enemies.add(new Spike(startX, startY, randSpeedX, randSpeedY, spikeBall));
  }
}
