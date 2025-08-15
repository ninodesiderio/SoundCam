////////////////////////B L O B I N S T R U M E N T//////////////////////////////////////////
//synth class (wavetables, oscillators, envelope and pan)
class BlobInstrument implements Instrument {


  Oscil sineOsc;
  Oscil squareOsc;
  Oscil triangleOsc;

  ADSR adsr;
  Pan pan;

  // Nuovi membri per memorizzare le informazioni del blob
  float blobFrequency;
  float blobAmplitude;
  float blobPan;


  // Nuovi membri per memorizzare le informazioni del colore e lo stato di inizializzazione
  int blobColor;

  // Nuove variabili per memorizzare i colori degli oscillatori
  color sineColor;
  color squareColor;
  color triangleColor;

  boolean blobColorInitialized = false;


  BlobInstrument(float frequency, float amplitude, float panValue) {
    float amp = 0.9f;
    float atk = 0.2f;
    float sus = 0f;
    float dec = 0.7f;
    float rel = 0.9f;


    pan = new Pan(panValue);

    float nearestFrequency = findNearestNoteFrequency(frequency);


    sineTable = new Wavetable(Waves.SINE);
    squareTable = new Wavetable(Waves.SQUARE);
    triangleTable = new Wavetable(Waves.TRIANGLE);


    sineOsc = new Oscil(nearestFrequency, amplitude, sineTable);
    squareOsc = new Oscil(nearestFrequency, amplitude, squareTable);
    triangleOsc = new Oscil(nearestFrequency, amplitude, triangleTable);

    // Configura gli oscillatori e l'ADSR
    sineOsc.setFrequency(nearestFrequency);
    squareOsc.setFrequency(nearestFrequency);
    triangleOsc.setFrequency(nearestFrequency);

    adsr = new ADSR(amp, atk, sus, dec, rel);

    sineOsc.patch(adsr);
    squareOsc.patch(adsr);
    triangleOsc.patch(adsr);

    sineOsc.patch(pan);
    squareOsc.patch(pan);
    triangleOsc.patch(pan);
  }

  void noteOn(float dur) {
    adsr.noteOn();
    adsr.patch(out);
    pan.patch(out);
  }

  void noteOff() {
    adsr.unpatchAfterRelease(out);
    adsr.noteOff();
    pan.unpatch(out);
  }
  // set the color of the note
  void setBlobColor(color blobColor) {
    this.blobColor = blobColor;
    this.blobColorInitialized = true;
  }
}
//////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////B L O B N O T E S///////////////////////////////////////////////
//spawn an instance of the blobInstrument with individually mapped pan, frequency and color.
class BlobNote {
  int blobIndex;
  float startTime;

  BlobNote(int blobIndex, float startTime, Blob b) {

    // Calcola le coordinate del centro del blob
    blobCenterX = b.xMin * width + 0.5 * b.w * width;
    blobCenterY = b.yMin * height + 0.5 * b.h * height;

    this.blobIndex = blobIndex;
    this.startTime = startTime;

    //blobNoteValues
    float frequency = map(perimeter, minPerimeter, maxPerimeter, maxFrequency, minFrequency);
    float nearestFrequency = findNearestNoteFrequency(frequency);
    float normalizedAmplitude = map(perimeter, minPerimeter, maxPerimeter, 0.0, 1.0);
    float blobPan = map(blobCenterX, 0, width, -1, 1);

    // create a text under the blob's bonding box
    String frequencyText = "Frequency: " + nf(nearestFrequency, 0, 2)+ "Hz";
    float textWidth = textWidth(frequencyText);
    float textX = blobCenterX - textWidth / 2;
    float textY = (b.yMin + b.h) * height + 20;

    text(frequencyText, textX, textY);

    //spawn a particle
    particleSystem.addParticle(blobCenterX, blobCenterY);

    //instance a note
    BlobInstrument blobInstrument = new BlobInstrument(frequency, normalizedAmplitude*0.04, blobPan);
    out.playNote(0 + 0, 0.1, blobInstrument);
  }
}

////////////////////////////////////////////////////////////////////////////////////////////
//Fine-Tune the note to the nearest frequency
float findNearestNoteFrequency(float targetFrequency) {
  float closestFrequency = allOctaves[0];
  float minDifference = abs(targetFrequency - closestFrequency);

  for (int i = 1; i < allOctaves.length; i++) {
    float difference = abs(targetFrequency - allOctaves[i]);
    if (difference < minDifference) {
      minDifference = difference;
      closestFrequency = allOctaves[i];
    }
  }

  return closestFrequency;
}
////////////////////////////////////////////////////////////////////////////////////////////
//Color picked by the center gets converted to a value

int getBlobColor() {

  //convert float to int to create a color
  int blobCenterXInt = int(blobCenterX);
  int blobCenterYInt = int(blobCenterY);

  //will put the center of the bonding box
  ellipse(blobCenterX, blobCenterY, 2, 2);

  //calculate pixel center value
  int pixelIndex = blobCenterYInt * width + blobCenterXInt;


  if (pixels != null && pixelIndex >= 0 && pixelIndex < pixels.length) {
    //return pixel value to the blob
    return pixels[pixelIndex];
  }

  //if there is no color found return white
  return color(255, 255, 255);
}
