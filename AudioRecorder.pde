//////////////////////////////////////////////////////////////////////////
//Save file when exit the sketch and listen.
//Rename file if you want to edit, otherwise it will override with the next sketch run.

void exit() {
  recorder.endRecord();
  out.close();
  minim.stop();

  player = new FilePlayer( recorder.save() );
  player.patch( out );
  player.play();
  super.exit();
}
