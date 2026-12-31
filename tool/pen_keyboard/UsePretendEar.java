package com.dearday.penkeyboard;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.ComponentName;
import android.content.Context;
import android.os.Bundle;
import android.speech.SpeechRecognizer;

/**
 * Asks Android to use {@link PretendEar} for speech on the device, as Android's own tests do. It holds for one minute.
 * am instrument --no-hidden-api-checks -w com.dearday.penkeyboard/.UsePretendEar
 */
public class UsePretendEar extends Instrumentation {
    @Override
    public void onCreate(Bundle arguments) {
        super.onCreate(arguments);
        start();
    }

    @Override
    public void onStart() {
        Bundle said = new Bundle();
        try {
            Context here = getContext();
            getUiAutomation().adoptShellPermissionIdentity();
            said.putString("available", "" + SpeechRecognizer.isOnDeviceRecognitionAvailable(here));
            runOnMainSync(() -> {
                try {
                    SpeechRecognizer any = (SpeechRecognizer) SpeechRecognizer.class
                            .getMethod("createOnDeviceTestingSpeechRecognizer", Context.class).invoke(null, here);
                    SpeechRecognizer.class.getMethod("setTemporaryOnDeviceRecognizer", ComponentName.class)
                            .invoke(any, new ComponentName(here, PretendEar.class));
                    said.putString("set", "yes");
                } catch (Exception e) {
                    said.putString("set", "no: " + e + " " + e.getCause());
                }
            });
            // Android does it a little later, and asks for the permission then.
            Thread.sleep(2000);
        } catch (Exception e) {
            said.putString("failed", e.toString());
        }
        finish(Activity.RESULT_OK, said);
    }
}
