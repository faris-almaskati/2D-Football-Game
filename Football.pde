class Football extends Enemy // start of Football child class - extends Enemy parent class
{
  // data memebers
  float prevX, prevY; // previous position
  boolean countedSave = false;

  Football(float x, float y, float speedX, float speedY, PImage img) //constructor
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
  @Override // overriding the move method
    void move() {
    if (frozen) {
      freezeTimer = freezeTimer - 1;
      if (freezeTimer <= 0) {
        frozen = false; // unfreeze after timer runs out
      }
      return; // skip movement while frozen
    }
    prevX = x;
    prevY = y;
    super.move(); // calling the super keyword
  }
  @Override // overriding the collision method
    void collision(Enemy other) {   // collision with enemy
    float d = dist(x, y, other.x, other.y);
    float minDist = 30; // fixed radius for football collisions
    if (d < minDist) {
      super.collision(other); // calling the super keyword
    }
  }
  @Override // overriding the clampVelocity method
    void clampVelocity(float maxSpeed) {
    super.clampVelocity(maxSpeed);
  }
  @Override
    void checkGoal(Goal g) {
    // call your Goals scoring logic
    g.checkGoal(this);
  }

  @Override
    void checkGoalie(Keeper k) {
    k.collision(this);  // call your Keepers collision logic
    float d = dist(this.x, this.y, k.x, k.y);
    if (!countedSave && d < this.img.width/2 + k.img.width/2) {
      countedSave = true;
      active = false; // deactivate so its removed in cleanup
    }
  }
}
