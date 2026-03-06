abstract class Enemy // start of Enemy abstract class
{
  // shared data memebers
  float x, y;
  float speedX, speedY;
  float angle;
  PImage img;
  boolean active = true; //track if enemy is still alive
  boolean frozen = false;
  int freezeTimer = 0;
  Enemy(float x, float y, float speedX, float speedY, PImage img) { // constructor
    this.x = x;
    this.y = y;
    this.speedX = speedX;
    this.speedY = speedY;
    this.img = img;
  }

  //methods
  void move() {
    if (!active) return;
    if (frozen) {
      freezeTimer--;
      if (freezeTimer <= 0) frozen = false;
      return; // skip movement while frozen
    }
    x += speedX;   // update horizontal position
    y += speedY;   // update vertical position

    float speed = sqrt(speedX*speedX + speedY*speedY);
    angle += speed * 0.02; // spin animation proportional to velocity

    float radius = img.width / 2.0;

    // left wall
    if (x < radius) {
      x = radius;
      speedX = abs(speedX); // force moving right
    }
    // right wall
    if (x > width - radius) {
      x = width - radius;
      speedX = -abs(speedX); // force moving left
    }
    // top wall
    if (y < radius) {
      y = radius;
      speedY = abs(speedY); // force moving down
    }
    // bottom wall
    if (y > height - radius) {
      y = height - radius;
      speedY = -abs(speedY); // force moving up
    }
  }
  void display() {
    if (!active) return;
    // Draw ball at (x,y)
    pushMatrix(); // isolate transformations
    translate(x, y);
    rotate(angle); // rotate by angle
    imageMode(CENTER); // ball is centered
    image(img, 0, 0);
    popMatrix(); // isolate transformations
  }
  // collision with enemy
  void collision(Enemy other) {
    float d = dist(x, y, other.x, other.y);
    float minDist = (img.width/2) + (other.img.width/2);

    if (d < minDist) { //collision logic
      //swap velocities
      float tempX = speedX; // a temporary variable used for swapping
      float tempY = speedY;
      speedX = other.speedX;
      speedY = other.speedY;
      other.speedX = tempX;
      other.speedY = tempY;

      //push balls apart to avoid jitter
      float overlap = minDist - d;

      //find the angle of the line connecting the two ball centers
      float angle = atan2(y - other.y, x - other.x);

      //compute how far to push each ball along that line
      float moveX = cos(angle) * overlap / 2;
      float moveY = sin(angle) * overlap / 2;

      x += moveX;
      y += moveY;
      other.x -= moveX;
      other.y -= moveY;
    }

    clampVelocity(8);
    other.clampVelocity(8); // max speed is set at 10 for both objects
  }

  //method to clamp velocity after collisions
  void clampVelocity (float maxSpeed) {
    float speed = sqrt(speedX*speedX + speedY*speedY);
    if (speed > maxSpeed) {
      speedX = (speedX / speed) * maxSpeed;
      speedY = (speedY / speed) * maxSpeed;
    }
  }
  // abstract methods to force each Enemy subclass to implement its own checkGoal and checkGoalie logic
  abstract void checkGoal(Goal g);
  abstract void checkGoalie(Keeper g);
}
