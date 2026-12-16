package com.hitkill.outlast;
import android.app.Activity;
import android.graphics.*;
import android.os.Bundle;
import android.view.*;
import android.widget.*;
public class GameActivity extends Activity {
  GameView view;
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    requestWindowFeature(Window.FEATURE_NO_TITLE);
    getWindow().setFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN, WindowManager.LayoutParams.FLAG_FULLSCREEN);
    view = new GameView(this);
    setContentView(view);
  }
  class GameView extends SurfaceView implements Runnable {
    Thread t; boolean run = true;
    float px = 0, py = 0, bat = 100;
    boolean light = true;
    Paint p = new Paint();
    public GameView(Activity a) { super(a); setFocusable(true); }
    @Override public void run() {
      long last = System.nanoTime();
      while (run) {
        long now = System.nanoTime();
        float dt = (now - last) / 1e9f; last = now;
        if (dt > 0.05f) dt = 0.05f;
        if (light) bat -= dt * 1.5f;
        if (bat < 0) { bat = 0; light = false; }
        Canvas c = getHolder().lockCanvas();
        if (c != null) {
          c.drawColor(Color.BLACK);
          // corredor - 3 linhas de perspectiva, barato pra GPU
          p.setColor(Color.rgb(30,30,30)); p.setStrokeWidth(4);
          c.drawLine(getWidth()/2, getHeight()/2, 0, getHeight(), p);
          c.drawLine(getWidth()/2, getHeight()/2, getWidth(), getHeight(), p);
          c.drawLine(0, getHeight()/2, getWidth(), getHeight()/2, p);
          // lanterna / visao noturna
          if (light) {
            p.setColor(Color.argb(60, 180, 255, 180));
            c.drawCircle(getWidth()/2 + px, getHeight()/2 + py, 320, p);
          }
          p.setColor(Color.WHITE); p.setTextSize(42);
          c.drawText("BATERIA: " + (int)bat + "%", 30, 60, p);
          c.drawText("TOQUE: Lanterna | ARRASTA: Andar", 30, getHeight()-40, p);
          if (bat <= 0) { p.setColor(Color.RED); c.drawText("BATERIA ACABOU - ACHE UMA PILHA", 30, 140, p); }
          getHolder().unlockCanvasAndPost(c);
        }
        try { Thread.sleep(33); } catch (Exception e) {}
      }
    }
    @Override public boolean onTouchEvent(MotionEvent e) {
      if (e.getAction() == MotionEvent.ACTION_DOWN) {
        if (e.getY() < getHeight() * 0.8f) light = !light;
        else bat = 100;
      } else if (e.getAction() == MotionEvent.ACTION_MOVE) {
        px = (e.getX() - getWidth()/2) * 0.2f;
        py = (e.getY() - getHeight()/2) * 0.2f;
      }
      return true;
    }
    @Override protected void onAttachedToWindow() { super.onAttachedToWindow(); t = new Thread(this); t.start(); }
    @Override protected




}
}
