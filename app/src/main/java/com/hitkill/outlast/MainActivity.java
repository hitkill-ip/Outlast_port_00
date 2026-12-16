package com.hitkill.outlast;
import android.app.Activity;
import android.os.Bundle;
import android.widget.*;
import android.view.View;
public class MainActivity extends Activity {
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    LinearLayout l = new LinearLayout(this);
    l.setOrientation(LinearLayout.VERTICAL);
    TextView t = new TextView(this);
    t.setText("Outlast Android - Performance\nBaixo / 30 FPS / 720p");
    t.setTextSize(20);
    Button btn = new Button(this);
    btn.setText("JOGAR");
    btn.setOnClickListener(v -> {
      Toast.makeText(this, "Iniciando Outlast...", Toast.LENGTH_SHORT).show();
    });
    l.addView(t); l.addView(btn);
    setContentView(l);
  }
}
