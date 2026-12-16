package com.hitkill.outlast;
import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
public class MainActivity extends Activity {
  private static final int PICK_FOLDER = 1001;
  private TextView t;
  private Button btnSelect, btnPlay;
  private Uri folderUri;
  @Override protected void onCreate(Bundle b) {
    super.onCreate(b);
    LinearLayout l = new LinearLayout(this);
    l.setOrientation(LinearLayout.VERTICAL);
    l.setPadding(40, 40, 40, 40);
    t = new TextView(this);
    t.setTextSize(20);
    btnSelect = new Button(this);
    btnSelect.setText("SELECIONAR PASTA DO JOGO");
    btnPlay = new Button(this);
    btnPlay.setText("JOGAR");
    String saved = getSharedPreferences("outlast", MODE_PRIVATE).getString("folder_uri", null);
    if (saved != null) folderUri = Uri.parse(saved);
    btnSelect.setOnClickListener(v -> {
      Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
      i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
      startActivityForResult(i, PICK_FOLDER);
    });
    btnPlay.setOnClickListener(v -> {
      if (folderUri == null) {
        Toast.makeText(this, "Selecione a pasta primeiro!", Toast.LENGTH_LONG).show();
      } else {
        Toast.makeText(this, "Iniciando com pasta: " + folderUri.getLastPathSegment(), Toast.LENGTH_SHORT).show();
      }
    });
    l.addView(t); l.addView(btnSelect); l.addView(btnPlay);
    setContentView(l);
    updateUI();
  }
  @Override protected void onActivityResult(int req, int res, Intent data) {
    super.onActivityResult(req, res, data);
    if (req == PICK_FOLDER && res == RESULT_OK && data != null && data.getData() != null) {
      folderUri = data.getData();
      getContentResolver().takePersistableUriPermission(folderUri, Intent.FLAG_GRANT_READ_URI_PERMISSION);
      getSharedPreferences("outlast", MODE_PRIVATE).edit().putString("folder_uri", folderUri.toString()).apply();
      Toast.makeText(this, "Pasta selecionada!", Toast.LENGTH_SHORT).show();
      updateUI();
    }
  }
  private void updateUI() {
    if (folderUri != null) {
      t.setText("Outlast Android\nPasta: " + folderUri.getLastPathSegment() + "\nStatus: OK - Pronto pra jogar");
      btnPlay.setEnabled(true); btnPlay.setAlpha(1f);
    } else {
      t.setText("Outlast Android\nPasta: Nenhuma selecionada\nSelecione a pasta do jogo");
      btnPlay.setEnabled(false); btnPlay.setAlpha(0.5f);
    }
  }
}
