package com.dearday.penkeyboard;

import android.graphics.Color;
import android.inputmethodservice.InputMethodService;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.provider.Settings;
import android.text.InputType;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.MotionEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.widget.FrameLayout;

/**
 * A pretend keyboard for the device check. It covers part of the screen, and "reads" every pen
 * stroke as the word Hello, or as a 7 in a number field. It says what happens in the log.
 */
public class PenKeyboard extends InputMethodService {
    private static final String TAG = "PenKeyboard";
    private final Handler later = new Handler(Looper.getMainLooper());
    private final Runnable finish = () -> finishStylusHandwriting();
    private boolean writing;
    private long asked;

    @Override
    public View onCreateInputView() {
        View keys = new View(this);
        keys.setBackgroundColor(Color.DKGRAY);
        FrameLayout all = new FrameLayout(this);
        // About as much as real keyboards take, on a phone and on a tablet held sideways.
        DisplayMetrics screen = getResources().getDisplayMetrics();
        int height = screen.heightPixels * (screen.widthPixels > screen.heightPixels ? 52 : 38) / 100;
        all.addView(keys, new FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, height));
        keys.addOnLayoutChangeListener((v, l, t, r, b, ol, ot, or, ob) -> v.post(() -> sayTop(v)));
        return all;
    }

    private void sayTop(View keys) {
        int[] at = new int[2];
        keys.getLocationOnScreen(at);
        Log.i(TAG, "keyboard top " + at[1]);
    }

    @Override
    public void onWindowShown() {
        Log.i(TAG, "keyboard shown");
    }

    @Override
    public void onWindowHidden() {
        Log.i(TAG, "keyboard hidden");
    }

    @Override
    public boolean onEvaluateInputViewShown() {
        super.onEvaluateInputViewShown();
        return true;
    }

    @Override
    public boolean onEvaluateFullscreenMode() {
        return false;
    }

    @Override
    public void onStartInput(EditorInfo field, boolean restarting) {
        Log.i(TAG, "field type " + field.inputType + " again " + restarting);
    }

    @Override
    public boolean onStartStylusHandwriting() {
        EditorInfo field = getCurrentInputEditorInfo();
        boolean known = field != null && field.inputType != InputType.TYPE_NULL && getCurrentInputConnection() != null;
        Log.i(TAG, "pen starts, field known " + known);
        writing = known;
        asked = SystemClock.uptimeMillis();
        return known;
    }

    @Override
    public void onStylusHandwritingMotionEvent(MotionEvent e) {
        if (asked > 0) Log.i(TAG, "pen was down for " + (asked - e.getDownTime()) + " ms before the keyboard was asked");
        asked = 0;
        if (e.getActionMasked() != MotionEvent.ACTION_UP) return;
        InputConnection field = getCurrentInputConnection();
        boolean number = (getCurrentInputEditorInfo().inputType & InputType.TYPE_MASK_CLASS) == InputType.TYPE_CLASS_NUMBER;
        Log.i(TAG, "pen stroke read, field there " + (field != null));
        if (writing && field != null) field.commitText(number ? "7" : "Hello ", 1);
        later.removeCallbacks(finish);
        // Real keyboards wait much longer for the next word. The check asks for that where it matters.
        later.postDelayed(finish, Settings.Global.getInt(getContentResolver(), "pen_keyboard_waits", 600));
    }

    @Override
    public void onFinishStylusHandwriting() {
        Log.i(TAG, "pen ends");
        writing = false;
    }
}
