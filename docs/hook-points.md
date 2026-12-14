# Hook points (Waze 5.27-5.28, classes5.dex)

All three are in the smali that `scripts/inject.py` edits. They are matched by method signature
and surrounding code, never by line number.

## 1. `com/waze/i/b/a/k.smali` - `flush(III)V`

Called when the audio pipeline flushes: a prompt ended and the stream format is declared.
Injected at the start of the method:

```smali
invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->done()V
invoke-static {p1, p2}, Lcom/waze/aare/NavigationPcmClient;->configure(II)V
```

`p1`/`p2` are the sample rate and channel count; the client forwards them to AARE before the
first chunk of the next prompt.

## 2. `com/waze/i/b/a/k.smali` - `handleBuffer(Ljava/nio/ByteBuffer;)V`

One PCM buffer from the tee. The buffer is duplicated so Waze's own pipeline is untouched:

```smali
invoke-virtual {p1}, Ljava/nio/ByteBuffer;->duplicate()Ljava/nio/ByteBuffer;
move-result-object v1
invoke-virtual {v1}, Ljava/nio/ByteBuffer;->remaining()I
move-result v0
if-lez v0, :aare_skip_buffer
new-array v0, v0, [B
invoke-virtual {v1, v0}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;
invoke-static {v0}, Lcom/waze/aare/NavigationPcmClient;->feed([B)V
:aare_skip_buffer
```

The method has `.registers 3`, so `v1` does not exist yet: the script raises it to 4. Extra
registers are locals added at the front, so `p0`/`p1` keep meaning the same argument. `v1` is
not used elsewhere in the method.

## 3. `com/waze/i/b/a/w.smali` - the audio-service constructor

The constructor whose first argument is an `Application` (its exact signature changes between
Waze builds, so it is matched on that). Injected before the last `return-void`:

```smali
iget-object v0, p0, Lcom/waze/i/b/a/w;->a:Landroid/app/Application;
invoke-static {v0}, Lcom/waze/aare/NavigationPcmClient;->init(Landroid/content/Context;)V
```

Binds once, when Waze's audio service is created.

## Why these anchors

- `flush` and `handleBuffer` belong to the `TeeAudioProcessor.AudioBufferSink` implementation
  (`com.waze.i.b.a.k`), the class Waze uses to tee its navigation audio.
- The constructor of `com.waze.i.b.a.w` is where the audio service is built, so the bind happens
  once and has a `Context`.
- If Waze changes these classes, `inject.py` fails loudly ("expected exactly one method ...")
  instead of corrupting the dex.
