//////////////////////////////////////////////
////PARTICLE SYSTEM///////////////////////////

//This particle system will spawn a particle for each note that is generated and it will adapt to its perimeter.

class Particle {
  PVector position;
  PVector velocity;
  PVector acceleration;
  float lifespan;
  float radius;
  Particle(PVector l) {
    acceleration = new PVector(0, 0.08);
    velocity = new PVector(random(-1, 1), random(-2, 0));
    position = l.copy();
    lifespan = 255.0;
    float minRadius = perimeter*0.01;
    float maxRadius= perimeter *0.05;
    radius= random(minRadius, maxRadius);  
  }

  void run() {
    update();
    display();
  }

  // Method to update position
  void update() {
    velocity.add(acceleration);
    position.add(velocity);
    lifespan -= 10.0;
    radius += 0.7;
  }

  // Method to display
  void display() {
    stroke(255- red(blobColor), 255- green(blobColor), 255 - blue(blobColor), lifespan);
    noFill();
    strokeWeight(1);
    ellipse(position.x, position.y, radius, radius);
  }

  boolean isDead() {
    if (lifespan < 0.0) {
      return true;
    } else {
      return false;
    }
  }
}

class ParticleSystem {
  ArrayList<Particle> particles;

  ParticleSystem() {
    particles = new ArrayList<Particle>();
  }

  void addParticle(float x, float y) {
    particles.add(new Particle(new PVector(x, y)));
  }

  void run() {
    for (int i = particles.size() - 1; i >= 0; i--) {
      Particle particle = particles.get(i);
      particle.run();
      if (particle.isDead()) {
        particles.remove(i);
      }
    }
  }
}
