class Spike extends Enemy // start of Spike child class - extends Enemy parent class
{
  // data memebers
  float prevX, prevY; // previous position
  float angle;
  Spike(float x, float y, float speedX, float speedY, PImage img) //constructor
  {
    super(x, y, speedX, speedY, img); // call the Enemy constructor to initialize values
    angle=0; // set angle to zero
    // initialize previous position to starting position
    prevX = x;
    prevY = y;
  }

  // methods
  @Override // overriding the display method
    void display() {
    super.display(); // calling the super keyword
  }
  @Override // overriding the display method
    void move() {
    if (!active) return;
    prevX = x;
    prevY = y;
    super.move(); // calling the super keyword
  }
  // spike dissapears if it enters goal area
  @Override
    void checkGoal(Goal g) {
    // spike fully inside rectangle
    if (!active) return;
    if (x > g.x && x < g.x + g.w && y > g.y && y < g.y + g.h) {
      active = false; // spike disappears
    }
  }
  // check collision with goalie
  @Override
    void checkGoalie(Keeper g) {
    if (!active) return;
    float d = dist(x, y, g.x, g.y);
    float radius = g.img.width/2; // collision radius based on goalie size
    if (d < radius) {
      explosions.add(new Explosion((x + g.x)/2, (y + g.y)/2, explosionFrames)); // explosion animation when the spike strikes the goalie
      active = false; // spike disappears
      g.freeze(180);  // freeze goalie for 3 seconds (assuming 60fps → 180 frames)
    }
  }
  @Override // overriding the collision method
    void collision(Enemy other) {   // collision with enemy
    super.collision(other); // calling the super keyword
  }
  @Override // overriding the clampVelocity method
    void clampVelocity(float maxSpeed) {
    super.clampVelocity(maxSpeed);
  }
}
