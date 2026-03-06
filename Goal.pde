class Goal // start of Football class
{
  // data memebers
  float x, y;
  float w, h;  // width and height of the goal
  PImage img;

  Goal(float x, float y, float w, float h, PImage img) //constructor
  {
    this.x=x;
    this.y=y;
    this.w = w;
    this.h = h;
    this.img=img;
  }

  //methods
  // boundary helpers
  float goalLeft() {
    return x;
  }
  float goalRight() {
    return x + w;
  }
  float goalTop() {
    return y;
  }
  float goalBottom() {
    return y + h;
  }
  void display() {
    imageMode(CORNER); // draw goal from top-left
    image(img, x, y, w, h);
  }
  void checkGoal(Football other) { // checks if the ball enters the goal boundries
    float bx = other.x; // center of ball
    float by = other.y;
    float radius  = other.img.width/2;  // ball radius

    float distTopRight = dist(bx, by, goalRight(), goalTop());     // distance to top-right corner
    float distBottomRight = dist(bx, by, goalRight(), goalBottom());     // distance to bottom-right corner


    // ball fully inside rectangle
    if (bx - radius > goalLeft() && bx + radius < goalRight() && by - radius > goalTop() && by + radius < goalBottom()) {
      other.active = false;  // mark inactive
      tracker.addGoal(); // increment goals

      // spawn a new ball at right side
      float startX = width - 40;
      float startY = random(50, height - 50);

      // direction vector to goal
      float dx = x - startX;
      float dy = y - startY;
      float magnitude = sqrt(dx*dx + dy*dy);
      dx /= magnitude;
      dy /= magnitude;

      float speed = random(13, 17);
      float randSpeedX = dx * speed;
      float randSpeedY = dy * speed;

      // add new football to the arrayList
      Football f = new Football(startX, startY, randSpeedX, randSpeedY, other.img);
      enemies.add(f);
    }
    // ball hits top horizontal line
    else if (abs(by - goalTop()) <= radius && bx >= goalLeft() && bx <= goalRight()) {
      other.speedY *= -1; // reverse vertical direction
      other.y = goalTop() - radius; // move ball outside bar to prevent sticking
    }
    // ball hits bottom horizontal line
    else if (abs(by - goalBottom()) <= radius && bx >= goalLeft() && bx <= goalRight()) {
      other.speedY *= -1; // reverse vertical direction
      other.y = goalBottom() + radius; // move ball outside bar to prevent sticking
    }
    // ball hits top-right corner post
    else if (distTopRight <= radius) {
      // ball bounces off the corner by turning back in the main direction it was moving
      if (abs(other.speedX) > abs(other.speedY)) {
        other.speedX *= -1;
      } else {
        other.speedY *= -1;
      }
    }
    // ball hits bottom-right corner post
    else if (distBottomRight <= radius) {
      // ball bounces off the corner by turning back in the main direction it was moving
      if (abs(other.speedX) > abs(other.speedY)) {
        other.speedX *= -1;
      } else {
        other.speedY *= -1;
      }
    }
  }
}
