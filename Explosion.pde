class Explosion { // start of Explosion class
  // data memebers
  float x, y;
  int frame;           // current frame
  int maxFrames;       // total frames in animation
  boolean active;
  PImage[] frames;     // array of images for animation

  Explosion(float x, float y, PImage[] frames) //constructor
  {
    this.x = x;
    this.y = y;
    this.frames = frames;
    this.frame = 0;
    this.maxFrames = frames.length;
    this.active = true;
  }

  // methods
  void update() {
    if (!active) return;
    frame++;
    if (frame >= maxFrames) {
      active = false; // animation finished
    }
  }

  void render() {
    if (!active) return;
    int frameDelay = 5; // hold each frame for 5 frames (0.5 seconds)
    int displayFrame = frame / frameDelay; // map update count to frame index
    if (displayFrame >= maxFrames) {
      active = false; // animation finished
      return;
    }
    imageMode(CENTER);
    image(frames[displayFrame], x, y); // renders the image
  }

  boolean isActive() { // when explosion is still active
    return active;
  }
}
