///////////////////////////////////////////////////////////////////////////////

//////// B L O B D E T E C T I O N ////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////

void drawBlobs() {

  if (newFrame) {
    newFrame=false;

    image(cam, 0, 0, width, height);
    img.copy(cam, 0, 0, cam.width, cam.height, 0, 0, img.width, img.height);

    fastblur(img, 2);
    
    detector.setThreshold(0.3); // will detect bright areas whose luminosity > 0.3f;
    detector.computeBlobs(img.pixels);

    drawBlobsAndEdges(true, true);
  }
}


void drawBlobsAndEdges(boolean drawBlobs, boolean drawEdges) {
  noFill();
  Blob b;
  EdgeVertex eA, eB;

  for (int i = 0; i < detector.getBlobNb(); i++) {
    b = detector.getBlob(i);
    //use the current blobColor for the instruments' color (WIP)
    blobColor = getBlobColor();
    if (b != null) {
      if (drawEdges) {
        strokeWeight(2);
        //inverted blob color
        stroke(255- red(blobColor), 255- green(blobColor), 255 - blue(blobColor));

        for (int j = 0; j < b.getEdgeNb(); j++) {
          eA = b.getEdgeVertexA(j);
          eB = b.getEdgeVertexB(j);
          if (eA != null && eB != null)
            line(eA.x * width, eA.y * height, eB.x * width, eB.y * height);

          boolean noteFound = false;
          for (BlobNote note : activeNotes) {
            if (note.blobIndex == i) {
              noteFound = true;

              break;
            }
          }

          if (!noteFound) {

            //add a note!
            activeNotes.add(new BlobNote(i, 1, b));
          }
        }
      }


      for (int j = activeNotes.size() - 1; j >= 0; j--) {
        BlobNote note = activeNotes.get(j);
        if (millis() - note.startTime > noteInterval) {
          activeNotes.remove(j);
        }
      }

      //bondingbox
      if (drawBlobs) {

        strokeWeight(1);
        stroke(255- red(blobColor), 255- green(blobColor), 255 - blue(blobColor));
        rect(b.xMin * width, b.yMin * height, b.w * width, b.h * height);
        //perimeter formula
        perimeter = 2 * b.w * width + 2 * b.h * height;
      }
    }
  }
}

//////////////////////////////////////////////

void fastblur(PImage img, int radius)
{
  if (radius<1) {
    return;
  }
  int w=img.width;
  int h=img.height;
  int wm=w-1;
  int hm=h-1;
  int wh=w*h;
  int div=radius+radius+1;
  int r[]=new int[wh];
  int g[]=new int[wh];
  int b[]=new int[wh];
  int rsum, gsum, bsum, x, y, i, p, p1, p2, yp, yi, yw;
  int vmin[] = new int[max(w, h)];
  int vmax[] = new int[max(w, h)];
  int[] pix=img.pixels;
  int dv[]=new int[256*div];
  for (i=0; i<256*div; i++) {
    dv[i]=(i/div);
  }

  yw=yi=0;

  for (y=0; y<h; y++) {
    rsum=gsum=bsum=0;
    for (i=-radius; i<=radius; i++) {
      p=pix[yi+min(wm, max(i, 0))];
      rsum+=(p & 0xff0000)>>16;
      gsum+=(p & 0x00ff00)>>8;
      bsum+= p & 0x0000ff;
    }
    for (x=0; x<w; x++) {

      r[yi]=dv[rsum];
      g[yi]=dv[gsum];
      b[yi]=dv[bsum];

      if (y==0) {
        vmin[x]=min(x+radius+1, wm);
        vmax[x]=max(x-radius, 0);
      }
      p1=pix[yw+vmin[x]];
      p2=pix[yw+vmax[x]];

      rsum+=((p1 & 0xff0000)-(p2 & 0xff0000))>>16;
      gsum+=((p1 & 0x00ff00)-(p2 & 0x00ff00))>>8;
      bsum+= (p1 & 0x0000ff)-(p2 & 0x0000ff);
      yi++;
    }
    yw+=w;
  }

  for (x=0; x<w; x++) {
    rsum=gsum=bsum=0;
    yp=-radius*w;
    for (i=-radius; i<=radius; i++) {
      yi=max(0, yp)+x;
      rsum+=r[yi];
      gsum+=g[yi];
      bsum+=b[yi];
      yp+=w;
    }
    yi=x;
    for (y=0; y<h; y++) {
      pix[yi]=0xff000000 | (dv[rsum]<<16) | (dv[gsum]<<8) | dv[bsum];
      if (x==0) {
        vmin[y]=min(y+radius+1, hm)*w;
        vmax[y]=max(y-radius, 0)*w;
      }
      p1=x+vmin[y];
      p2=x+vmax[y];

      rsum+=r[p1]-r[p2];
      gsum+=g[p1]-g[p2];
      bsum+=b[p1]-b[p2];

      yi+=w;
    }
  }
}
