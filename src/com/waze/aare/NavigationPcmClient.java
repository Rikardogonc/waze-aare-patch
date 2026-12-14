package com.waze.aare;

import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import android.os.IBinder;
import android.os.Parcel;
import android.os.RemoteException;
import android.util.Log;

import java.util.ArrayList;

/**
 * Hands the patched Waze's own navigation PCM to AARE's guidance channel.
 *
 * This is the phone-side mirror of AARE's NavigationPcmService. It talks AIDL transactions
 * directly so the Waze patch does not need to ship AARE's generated Binder classes.
 */
public final class NavigationPcmClient {
    private static final String TAG = "AareWazePcm";
    private static final String ACTION = "net.prototux.aare.audio.INavigationPcm";
    private static final String PACKAGE = "net.prototux.aare";
    private static final String CLASS = "net.prototux.aare.audio.NavigationPcmService";
    private static final String TOKEN = "aare-waze-guidance-2026";

    private static final int TRANSACTION_START = 1;
    private static final int TRANSACTION_FEED = 2;
    private static final int TRANSACTION_PROMPT_DONE = 3;

    private static volatile IBinder binder;
    private static int sourceRate = 48000;
    private static int sourceChannels = 2;
    private static volatile boolean startSent;
    private static volatile boolean loggedNoBinder;

    private static final Object lock = new Object();
    private static final ArrayList<byte[]> pending = new ArrayList<byte[]>();

    private static final ServiceConnection connection = new ServiceConnection() {
        @Override
        public void onServiceConnected(ComponentName name, IBinder service) {
            binder = service;
            Log.i(TAG, "AARE guidance bridge connected");
            startSent = false;
            sendStart();
            flush();
        }

        @Override
        public void onServiceDisconnected(ComponentName name) {
            binder = null;
            startSent = false;
            Log.i(TAG, "AARE guidance bridge disconnected");
        }
    };

    private NavigationPcmClient() {
    }

    /** Bind once, from a Waze context. Safe to call repeatedly. */
    public static void init(Context context) {
        if (context == null) {
            Log.i(TAG, "init called with null context");
            return;
        }
        try {
            Context app = context.getApplicationContext();
            Intent intent = new Intent(ACTION);
            intent.setComponent(new ComponentName(PACKAGE, CLASS));
            boolean bound = app.bindService(intent, connection, Context.BIND_AUTO_CREATE);
            Log.i(TAG, "init called; bindService returned " + bound);
        } catch (Throwable t) {
            Log.i(TAG, "AARE guidance bridge not available: " + t);
        }
    }

    /** Declare the Waze PCM format before the first chunk when known. */
    public static void configure(int sampleRate, int channels) {
        if (sampleRate > 0) sourceRate = sampleRate;
        if (channels > 0) sourceChannels = channels;
        startSent = false;
        Log.i(TAG, "configure " + sourceRate + " Hz / " + sourceChannels + " ch, binder=" + (binder != null));
        sendStart();
    }

    /** One 16-bit PCM chunk, little endian, interleaved. */
    public static void feed(byte[] pcm) {
        if (pcm == null || pcm.length == 0) return;
        if (binder == null && !loggedNoBinder) {
            loggedNoBinder = true;
            Log.i(TAG, "PCM arrived before binder; queuing " + pcm.length + " bytes");
        }
        if (binder == null) {
            synchronized (lock) {
                // Do not grow without bound if AARE is not installed.
                if (pending.size() > 200) pending.remove(0);
                pending.add(pcm);
            }
            return;
        }
        sendFeed(pcm);
    }

    /** Instruction finished; AARE keeps the guidance stream reusable. */
    public static void done() {
        transact(TRANSACTION_PROMPT_DONE, null);
    }

    private static void flush() {
        ArrayList<byte[]> copy;
        synchronized (lock) {
            if (pending.isEmpty()) return;
            copy = new ArrayList<byte[]>(pending);
            pending.clear();
        }
        for (byte[] pcm : copy) sendFeed(pcm);
    }

    private static void sendStart() {
        Parcel data = Parcel.obtain();
        try {
            data.writeInterfaceToken(ACTION);
            data.writeString(TOKEN);
            data.writeInt(sourceRate);
            data.writeInt(sourceChannels);
            transact(TRANSACTION_START, data);
            startSent = true;
        } finally {
            data.recycle();
        }
    }

    private static void sendFeed(byte[] pcm) {
        Parcel data = Parcel.obtain();
        try {
            data.writeInterfaceToken(ACTION);
            data.writeByteArray(pcm);
            transact(TRANSACTION_FEED, data);
        } finally {
            data.recycle();
        }
    }

    private static void transact(int code, Parcel data) {
        IBinder b = binder;
        if (b == null) return;
        Parcel owned = null;
        if (data == null) {
            owned = Parcel.obtain();
            owned.writeInterfaceToken(ACTION);
            data = owned;
        }
        Parcel reply = Parcel.obtain();
        try {
            b.transact(code, data, reply, 0);
            reply.readException();
        } catch (RemoteException | RuntimeException e) {
            Log.i(TAG, "AARE guidance bridge call failed: " + e);
        } finally {
            reply.recycle();
            if (owned != null) owned.recycle();
        }
    }
}
