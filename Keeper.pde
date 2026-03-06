class Keeper //start of Keeper class
{
  //data memebers
  float x, y;
  int size;
  PImage img;
  boolean locked = true; // flag to freeze position
  boolean frozen = false;  // track if goalie is frozen
  int freezeTimer = 0;     // countdown timer for freeze

  Keeper(float x, float y, int size, PImage img) //constructor
  {
    this.x=x;
    this.y=y;
    this.size=size;
    this.img=img;
  }

  //methods
  void display() {
    imageMode(CENTER); // keeper is centered
    image(img, x, y);
  }
  void move() {
    if (frozen) {
      freezeTimer--;
      if (freezeTimer <= 0) frozen = false;
      return; // skip movement while frozen
    }
    if (!locked) {        // only move if not locked
      this.y = mouseY;   // keeper moves up/down with the mouse
      goalKeeper.y = constrain(goalKeeper.y, footballGoal.goalTop()+20, footballGoal.goalBottom()-20); // restrict keeper movement to goal height
    }
  }
  void freeze(int frames) {
    frozen = true;
    freezeTimer = frames;
  }
  void changeLock() {
    locked = !locked;     // flip between locked/unlocked
  }
  void collision(Football other) { //collision bounding box
    // half sizes for bounding box
    float halfWidth = img.width/2;
    float halfHeight = img.height/2;
    float halfBall = other.img.width/2;

    // check rectangle overlap
    if (other.x + halfBall > x - halfWidth && other.x - halfBall < x + halfWidth && other.y + halfBall > y - halfHeight && other.y - halfBall < y + halfHeight) {
      tracker.addSave(); // increment saves
      // bounce horizontally only
      other.speedX *= -1;

      // vertical deflection
      if (other.y < y) {
        other.speedY = -abs(other.speedY);
      } else {
        other.speedY = abs(other.speedY);
      }

      // push ball outside keeper
      if (other.x < x) {
        other.x = x - halfWidth - halfBall;
      } else {
        other.x = x + halfWidth + halfBall;
      }
    }
  }
}
