import java.io.*;
// ★★★ 実験前に，各自が自分の学籍番号に書き換える ★★★
String myID = "0000xxx000";
int CompariMode = 0;// [0]: Solo, [1]: Multiple ← Solo に固定
int StimNum = 0;
int curY = 0;
int NumOfItems;
int NumOfCombi;
int NumOfSub = 100;// Solo モードの分解能（0〜100）
int NumOfMulNum = 10;
int MagVal = 0;
// ★★★ 用意したコンビニのロゴ枚数に合わせる ★★★
int NumOfConveni = 6;

int[] PairMat = new int[1000];// Matrix for pair
int[][] DataMat = new int[1000][1000];// Matrix for data
int tCount = 0;

int imgN1, imgN2;
int tPhase = 3;// 起動直後は教示画面(3)．Enter で試行(2)へ
String imgFolder = "";
String StimName = "";
String[] fileNames;
PImage[] myImgs;
String[] words = new String[1000];
String fName = "";
// 教示文などの日本語表示に使うフォント
// ★ 日本語が □ に化ける場合は，PC にあるフォント名に変更する
//   Windows 例："Meiryo" / "Yu Gothic" / "MS Gothic"
//   Mac 例    ："Hiragino Sans" / "YuGothic"
String jpFontName = "SansSerif";
PFont jpFont;
void setup() {
  size(1200, 800);

  jpFont = createFont(jpFontName, 32);
  textFont(jpFont);

  String myYear = "" + year();
  String myMonth = "" + nf(month(), 2, 0);
  String myDay = "" + nf(day(), 2, 0);
  String myHour = "" + nf(hour(), 2, 0);
  String myMinute = "" + nf(minute(), 2, 0);
  words[0] = myYear+ "/" + myMonth + "/"  + myDay + "/"  + myHour + ":"  + myMinute;
  fName = myID + "_" + myYear + "_" + myMonth + myDay + "_" + myHour + myMinute;

  // --- コンビニ刺激に自動固定（メニューは表示しない） ---
  NumOfItems = NumOfConveni;
  imgFolder = "imgs/";// この中に Img_01.jpg 〜 のロゴを入れる
  StimName = "Conveni";
  loadMyImages(imgFolder, NumOfItems);
  setCompariItems();
  setNextTrial();
  tPhase = 3;// まず教示文を表示（Enter で試行開始）
}
void draw() {
  background( 0 );
  if (tPhase == 0) {
    showMenu0();
  } else if (tPhase == 1) {
    showMenu1();
  } else if (tPhase == 2) {
    showStim();
  } else if (tPhase == 3) {
    showInstruction();
  }
}
void showInstruction() {
  textFont(jpFont);
  fill(255);
  textAlign(CENTER, CENTER);

  textSize(40);
  text("コンビニ 選好調査", width/2, height*0.15);

  textSize(24);
  String msg =
    "これから，コンビニのロゴを2つずつ表示します．\n\n" +
    "ロゴだけを見て，ブランドとして\n" +
    "「どちらが好き（魅力を感じる）か」を直感でお答えください．\n" +
    "＊ 普段どちらを使うか・どちらが近いかは考えないでください．\n\n" +
    "・左右の矢印キーで下のバーを動かし，好きなほうへ寄せます．\n" +
    "・真ん中＝五分五分，端に寄せるほど強い好みです．\n" +
    "・決まったら Enter キーで次のペアへ進みます．\n" +
    "・全ペアが終わると自動的に結果が保存されます．";
  text(msg, width/2, height*0.5);

  textSize(30);
  fill(255, 255, 0);
  text("準備ができたら　Enter　で開始", width/2, height*0.88);
}
void showStim() {
  float imgW = myImgs[0].width;
  float imgH = myImgs[0].height;
  float imgRatio = imgH / imgW;
  float imgX1, imgY1;
  float imgX2, imgY2;

  if ( imgW > width/3 ) {
    imgW = width/3;
    imgH = imgW * imgRatio;
  }

  imgX1 = width/3 - imgW/2;
  imgX2 = 2*width/3 - imgW/2;
  imgY1 = height/2 - imgH/2;
  imgY2 = height/2 - imgH/2;

  noStroke();
  image(myImgs[imgN1], imgX1, imgY1, imgW, imgH);
  image(myImgs[imgN2], imgX2, imgY2, imgW, imgH);

  float mX1, mX2, mY1, mY2;
  mX1 = float(width)*0.25;
  mX2 = float(width)*0.75;
  mY1 = float(height)*0.9;
  mY2 = float(height)*0.9;

  strokeWeight(2);
  stroke(255);
  line(mX1, mY1, mX2, mY2);
  line(mX1, mY1 - float(height)*0.05, mX1, mY1 + float(height)*0.05);
  line(mX2, mY1 - float(height)*0.05, mX2, mY1 + float(height)*0.05);

  strokeWeight(4);
  stroke(255, 255, 0);
  mX1 = float(width)*0.25 + float(width)*0.5 * float(MagVal)/float(NumOfSub);
  line(mX1, mY1, mX1, mY1 + float(height)*0.05);
  line(mX1, mY1, mX1 + float(height)*0.0125, mY1 + float(height)*0.0125);
  line(mX1, mY1, mX1 - float(height)*0.0125, mY1 + float(height)*0.0125);

  noStroke();
  fill(255, 255, 0);
  textSize(40);
  if (CompariMode == 1) {
    mX1 = float(width)*0.9; 
    text(MagVal, mX1, mY1);
    mX1 = float(width)*0.1; 
    text((NumOfSub-MagVal), mX1, mY1);
  }
  noFill();
}
void showMenu0() {
  textAlign(CENTER, CENTER);
  fill(255);

  textSize(20);
  text("Mode: ", width/8, height/5);
  text("Solo", 3*width/8, height/5);
  text("Multiple", 5*width/8, height/5);

  text("N = ", width/8, 2*height/5);
  text(NumOfSub, (3 + 2*CompariMode)*width/8, 2*height/5);

  noFill();
  strokeWeight(4);
  stroke(255, 255, 0);
  ellipse( (3 + 2*CompariMode)*width/8, height/5, width/8, height/10);
}
void showMenu1() {
  textAlign(CENTER, CENTER);
  fill(255);
  textSize(20);

  text("Food", width/8, height/5);
  text("Hero", 2*width/8, height/5);
  text("Idle", 3*width/8, height/5);
  text("Travel", 4*width/8, height/5);

  noFill();
  strokeWeight(4);
  stroke(255, 255, 0);
  ellipse( (1 + StimNum)*width/8, height/5, width/8, height/10);
}
void setCompariItems() {
  for (int i=0; i<1000; i++) {
    for (int j = 0; j<1000; j++) {
      DataMat[i][j] = 0;
    }
  }

  NumOfCombi = ( NumOfItems  * (NumOfItems-1)) / (2*1);
  int[] checkMat = new int[NumOfCombi];
  for ( int i=0; i<NumOfCombi; i++) {
    checkMat[i] = 0;
  }
  for (int i=0; i<NumOfCombi; i++) {
    int k = 1;
    while (k>0) {
      int tmp = int(random(0, NumOfCombi));
      if (checkMat[tmp] == 0) {
        PairMat[i] = tmp;
        checkMat[tmp] = 1;
        k=0;
      }
    } 
    //print(" " + PairMat[i]+";");
  }
  //println();
  //println("------------------");
}
void keyPressed() {
  if (key==CODED) {
    if (keyCode==LEFT) {
      if (tPhase ==2) {
        if (NumOfSub>20) {
          if (MagVal > 0) {
            MagVal = MagVal - 1;
          }
        }
      }
    }
    if (keyCode==RIGHT) {
      if (tPhase ==2) {
        if (NumOfSub>20) {
          if (MagVal < NumOfSub) {
            MagVal = MagVal + 1;
          }
        }
      }
    }
  }
}
void keyReleased() {
  if (key==CODED) {
    if (keyCode==DOWN) {
      if (tPhase == 0) {
        if ( CompariMode == 1) {
          if ( NumOfMulNum >2 ) {
            NumOfMulNum = NumOfMulNum - 1;
            NumOfSub = NumOfMulNum;
          }
        }
      }
    }
    if (keyCode==UP) {
      if (tPhase == 0) {
        if ( CompariMode == 1) {
          NumOfMulNum = NumOfMulNum + 1;
          NumOfSub = NumOfMulNum;
        }
      }
    }
    if (keyCode==LEFT) {
      if (tPhase == 0) {
        if (curY == 0) {
          CompariMode = 0;
          NumOfSub = 100;
        }
      } else if (tPhase ==1) {
        if (StimNum > 0) {
          StimNum = StimNum - 1;
        }
      } else if (tPhase ==2) {
        if (NumOfSub<=20) {
          if (MagVal > 0) {
            MagVal = MagVal - 1;
          }
        }
      }
    }
    if (keyCode==RIGHT) {
      if (tPhase == 0) {
        if (curY == 0) {
          CompariMode = 1;
          NumOfSub = NumOfMulNum;
        }
      } else if (tPhase ==1) {
        if (StimNum < 3) {
          StimNum = StimNum + 1;
        }
      } else if (tPhase ==2) {
        if (NumOfSub<=20) {
          if (MagVal < NumOfSub) {
            MagVal = MagVal + 1;
          }
        }
      }
    }
  }
  if ( key == ENTER) {
    if ( tPhase == 3) {
      tPhase = 2;// 教示画面 → 試行開始
    } else if ( tPhase == 0) {
      tPhase = 1;
    } else if ( tPhase == 1) {
      if (StimNum==0) {
        NumOfItems = 7;
        imgFolder = "imgs/Food/";
        StimName = "Food";
      }
      else if (StimNum==1) {
        NumOfItems = 9;
        imgFolder = "imgs/Hero/";
        StimName = "Hero";
      }
      else if (StimNum==2) {
        NumOfItems = 6;
        imgFolder = "imgs/Idle/";
        StimName = "Idle";
      }
      else if (StimNum==3) {
        NumOfItems = 8;
        imgFolder = "imgs/Travel/";
        StimName = "Travel";
      }
      loadMyImages(imgFolder, NumOfItems);

      setCompariItems();
      setNextTrial();

      tPhase = 2;
    } else if ( tPhase == 2) {
      DataMat[imgN1][imgN2] = NumOfSub - MagVal;
      DataMat[imgN2][imgN1] = MagVal;

      if ( tCount < (NumOfCombi-1)) {
        tCount = tCount + 1;
        setNextTrial();
      } else if (tCount == (NumOfCombi-1) ) {
        /*
        for(int i=0; i<NumOfItems; i++){
         for(int j=0; j<NumOfItems; j++){
         print(nf(DataMat[i][j],2,0) +", ");
         }
         println();
         }
         */
        Result();
        exit();
      }
    }
  }
}
void setNextTrial() {
  MagVal = NumOfSub / 2;

  int[] hMat = new int[NumOfItems-1];
  // println();
  for ( int i=0; i<NumOfItems-1; i++) {
    hMat[i] = NumOfItems - i - 1;
    // print(hMat[i] + ", ");
  }

  int k = 1;
  int hIdx = 0;
  int hNum = hMat[hIdx];
  int wNum = 0;
  for (int i=0; i<NumOfCombi; i++) {

    while (k>0) {
      if ( PairMat[tCount] < hNum) {
        wNum = hIdx + hMat[hIdx] - (hNum - PairMat[tCount]) + 1;
        k = 0;
      } else {
        hIdx = hIdx + 1;
        hNum = hNum + hMat[hIdx];
      }
    }
    // println(hIdx + " - " + wNum);
  }
  imgN1 = hIdx;
  imgN2 = wNum;
}
void loadMyImages(String folderName, int Num) {
  myImgs = new PImage[Num];
  for (int i=0; i<Num; i++) {
    myImgs[i] = loadImage(folderName + "Img_" + nf(i+1, 2, 0) + ".jpg");
    println(folderName + "Img_" + nf(i, 2, 0) + ".jpg");
  }
}

void Result() {
  String[] newWords = new String[NumOfItems+4];
  newWords[0] = myID + "," + words[0];
  if (CompariMode == 0) {
    newWords[1] = "Solo";
  } else if (CompariMode == 1) {
    newWords[1] = "Multiple";
  }
  newWords[2] = "" + NumOfSub;

  String str = "";
  for (int i=0; i<NumOfItems; i++) {
    str = str + ",Stim_"+nf(i+1, 2, 0);
  }
  newWords[3] = str;

  for (int i=0; i<NumOfItems; i++) {
    str = "Stim_"+nf(i+1, 2, 0);
    for (int j=0; j<NumOfItems; j++) {
      str = str + "," + DataMat[i][j];
    }
    newWords[i+4] = str;
  }
  saveStrings(fName+"_"+StimName+".csv", newWords);
}
