//////////////// V I D E O C A P T U R E //////////////////////////////////////////////
void captureEvent(Capture cam) {

  cam.read();

  newFrame = true;

  loadPixels();

  recorder.beginRecord();
}

//if you want to mirror flip your video (not recommended)

//void mirrorFlip() {
//  pushMatrix();
//  scale(-1, 1);
//  image(cam, -cam.width, 0);
//  popMatrix();
//}
