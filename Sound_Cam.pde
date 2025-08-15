//////// S O U N D C A M E R A ///////////
//Giovanni Locicero

//This sketch will generate some blobs detected by contrasting areas.
//The resulting perimeter and xPos of each blob creates a note value that can be panned left or right.
//The notes are fine-tuned by the Pentatonic C Major scale.
//When you exit the sketch, you will find a file called "SoundCam.wav" that will update every time you exit.
//Rename and move the file to another folder in order to use it for editing.

//Blob notes will also detect Color, but it still do not affect the actual note. (WIP)

//Tweak the noteInterval value or the blobThreshold to slightly change the behaviour of the sketch to your liking.

///////////// S E T U P //////////////////
import ddf.minim.*;
import ddf.minim.analysis.*;
import ddf.minim.effects.*;
import ddf.minim.signals.*;
import ddf.minim.spi.*;
import ddf.minim.ugens.*;
import processing.video.*;
import blobDetection.*;

//audio
Minim minim;
AudioOutput out;
AudioRecorder recorder;

Wavetable sineTable;
Wavetable squareTable;
Wavetable triangleTable;

//Keyboard
float[] allOctaves = {
  // C2-B2 Pentatonic Major
  65.41, 73.42, 82.41, 98.00, 110.00,
  // C3-B3 Pentatonic Major
  130.81, 146.83, 164.81, 196.00, 220.00,
  // C4-B4 Pentatonic Major
  261.63, 293.66, 329.63, 392.00, 440.00,
  // C5-B5 Pentatonic Major
  523.25, 587.33, 659.25, 783.99, 880.00,
  // C6-B6 Pentatonic Major
  1046.50, 1174.66, 1318.51, 1567.98, 1760.00
};

float minFrequency = allOctaves[0];
float maxFrequency = allOctaves[24];

float minPerimeter = allOctaves[0];
float maxPerimeter = allOctaves[24];

//Tweak this variable to change the intervals
float noteInterval = 50;

//blobDetection variables
Capture cam;
BlobDetection detector;
PImage img;
boolean newFrame=false;

//Other classes
ParticleSystem particleSystem;
FilePlayer player;

////////////////////////////////////////////////////////////////////////////////

//BlobNotes
float perimeter;
float prevPerimeter;
float blobCenterX;
float blobCenterY;
int blobColor;
ArrayList<BlobNote> activeNotes = new ArrayList<BlobNote>();

///////////////////////////////////////////////////////////////////////////////

void setup() {

  size(640, 480);

  //More stable with this framerate, depends on computer performance, tweak to your liking.
  frameRate(30);

  //audioSetup
  minim = new Minim(this);
  out = minim.getLineOut(Minim.STEREO, 2048);

  //particleSetup
  particleSystem = new ParticleSystem();
  
  // create a recorder that will record from the output to the filename specified
  // the file will be located in the sketch's root folder.
  recorder = minim.createRecorder(out, "Saved/YourSoundCam.wav");

  //VideoCapture setup
  cam = new Capture(this, 640, 480);
  cam.start();

  // BlobDetection
  img = new PImage(80, 60);
  detector = new BlobDetection(img.width, img.height);
  detector.setPosDiscrimination(true);
}

void draw() {
  drawBlobs();
  particleSystem.run();
}
