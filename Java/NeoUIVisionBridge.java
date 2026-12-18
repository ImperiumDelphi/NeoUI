package com.imperium.neoui.vision;

import android.graphics.Bitmap;
import android.graphics.Point;
import android.graphics.Rect;
import android.media.Image;
import android.util.Log;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.nio.ByteBuffer;
import java.util.List;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * NeoUIVisionBridge — Bridge on-device para Google ML Kit (Barcode + OCR)
 * sem acoplamento rigido em tempo de compilacao do JAR.
 *
 * Modos (aMode):
 *   0 = Off, 1 = QRCode, 2 = Barcode, 3 = BarcodeAndQR, 4 = OCR, 5 = All
 */
public class NeoUIVisionBridge {

   public interface Listener {
      void onVisionResult(String jsonResult);
      void onVisionError(String errorMessage);
   }

   private static final int IMAGE_FORMAT_NV21 = 17;

   private final Listener mListener;
   private final AtomicBoolean mBusy = new AtomicBoolean(false);
   private final ExecutorService mExecutor = Executors.newSingleThreadExecutor();
   private Object mBarcodeClient;
   private Object mTextClient;
   private Bitmap mRecycle;
   private boolean mReady;
   private int mFrameCount;

   public NeoUIVisionBridge(Listener listener) {
      this.mListener = listener;
   }

   /** O leitor sobe na primeira análise usando initializeIfNeeded com registrars explícitos. */
   private void ensureMlKit() throws Exception {
      if (mReady)
         return;
      Class<?> threadCls = Class.forName("android.app.ActivityThread");
      Object app = threadCls.getMethod("currentApplication").invoke(null);
      if (app == null)
         throw new IllegalStateException("Application ainda não existe");
      Class<?> ctx = Class.forName("com.google.mlkit.common.sdkinternal.MlKitContext");
      Class<?> contextCls = Class.forName("android.content.Context");
      java.util.ArrayList<Object> registrars = new java.util.ArrayList<Object>();
      String[] regNames = new String[] {
         "com.google.mlkit.common.internal.CommonComponentRegistrar",
         "com.google.mlkit.vision.common.internal.VisionCommonRegistrar",
         "com.google.mlkit.vision.barcode.internal.BarcodeRegistrar",
         "com.google.mlkit.vision.text.internal.TextRegistrar"
      };
      for (String regName : regNames) {
         try {
            Class<?> rc = Class.forName(regName);
            registrars.add(rc.getDeclaredConstructor().newInstance());
         } catch (Throwable ignored) {
         }
      }
      if (!registrars.isEmpty()) {
         try {
            ctx.getMethod("initializeIfNeeded", contextCls, java.util.List.class).invoke(null, app, registrars);
            mReady = true;
            Log.i("NeoUIVision", "MlKitContext initialized with " + registrars.size() + " registrars");
            return;
         } catch (Throwable ignored) {
         }
      }
      ctx.getMethod("initializeIfNeeded", contextCls).invoke(null, app);
      mReady = true;
      Log.i("NeoUIVision", "MlKitContext initialized (default discovery)");
   }

   private static String unwrapError(Throwable t) {
      Throwable cur = t;
      while (cur instanceof java.lang.reflect.InvocationTargetException && cur.getCause() != null) {
         cur = cur.getCause();
      }
      if (cur == null)
         return "unknown error";
      String msg = cur.getMessage();
      if (msg == null || msg.isEmpty())
         return cur.getClass().getSimpleName();
      return cur.getClass().getSimpleName() + ": " + msg;
   }

   private Object getBarcodeClient() throws Exception {
      if (mBarcodeClient == null) {
         Class<?> cls = Class.forName("com.google.mlkit.vision.barcode.BarcodeScanning");
         Method getClient = cls.getMethod("getClient");
         mBarcodeClient = getClient.invoke(null);
      }
      return mBarcodeClient;
   }

   private Object getTextClient() throws Exception {
      if (mTextClient == null) {
         Class<?> cls = Class.forName("com.google.mlkit.vision.text.TextRecognition");
         Class<?> optCls = Class.forName("com.google.mlkit.vision.text.latin.TextRecognizerOptions");
         Object opts = optCls.getField("DEFAULT_OPTIONS").get(null);
         Class<?> iface = Class.forName("com.google.mlkit.vision.text.TextRecognizerOptionsInterface");
         Method getClient = cls.getMethod("getClient", iface);
         mTextClient = getClient.invoke(null, opts);
      }
      return mTextClient;
   }

   /** Analisa um frame RGBA/Bitmap (ScanBitmap). Retorna na hora; o ML Kit corre no executor do bridge. */
   public void analyzeRGBA(byte[] rgbaBytes, int width, int height, int rotationDeg, int mode) {
      if (mode <= 0 || rgbaBytes == null || width <= 0 || height <= 0) {
         return;
      }
      if (!mBusy.compareAndSet(false, true)) {
         return;
      }
      try {
         mFrameCount++;
         if (mFrameCount == 1 || (mFrameCount % 25) == 0) {
            Log.i("NeoVisionDiag", "Bridge.analyzeNv21 #" + mFrameCount + " " + width + "x" + height + " rot=" + rotationDeg + " mode=" + mode);
         }
         ensureMlKit();
         Bitmap bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
         mRecycle = bmp;
         bmp.copyPixelsFromBuffer(ByteBuffer.wrap(rgbaBytes));
         Class<?> inputCls = Class.forName("com.google.mlkit.vision.common.InputImage");
         Method fromBmp = inputCls.getMethod("fromBitmap", Bitmap.class, int.class);
         Object inputImage = fromBmp.invoke(null, bmp, rotationDeg);
         int effW = (rotationDeg == 90 || rotationDeg == 270) ? height : width;
         int effH = (rotationDeg == 90 || rotationDeg == 270) ? width : height;
         runPipelines(inputImage, effW, effH, mode);
      } catch (Throwable t) {
         finishError("MLKit unavailable or failed: " + unwrapError(t));
      }
   }

   /** NV21 empacotado (Y + VU). A cópia fica no bridge: o chamador libera o array ao voltar. */
   public void analyzeNv21(byte[] nv21, int width, int height, int rotationDeg, int mode) {
      if (mode <= 0 || nv21 == null || width <= 0 || height <= 0) {
         return;
      }
      if (!mBusy.compareAndSet(false, true)) {
         return;
      }
      try {
         mFrameCount++;
         if (mFrameCount == 1 || (mFrameCount % 25) == 0) {
            Log.i("NeoVisionDiag", "Bridge.analyzeNv21 #" + mFrameCount + " " + width + "x" + height + " rot=" + rotationDeg + " mode=" + mode);
         }
         ensureMlKit();
         byte[] owned = java.util.Arrays.copyOf(nv21, nv21.length);
         Class<?> inputCls = Class.forName("com.google.mlkit.vision.common.InputImage");
         Method fromBytes = inputCls.getMethod("fromByteArray", byte[].class, int.class, int.class, int.class, int.class);
         Object inputImage = fromBytes.invoke(null, owned, width, height, rotationDeg, IMAGE_FORMAT_NV21);
         int effW = (rotationDeg == 90 || rotationDeg == 270) ? height : width;
         int effH = (rotationDeg == 90 || rotationDeg == 270) ? width : height;
         runPipelines(inputImage, effW, effH, mode);
      } catch (Throwable t) {
         finishError("MLKit NV21 error: " + unwrapError(t));
      }
   }

   /** Analisa diretamente um android.media.Image. A imagem precisa permanecer válida até o listener. */
   public void analyzeMediaImage(Image mediaImage, int rotationDeg, int mode) {
      if (mode <= 0 || mediaImage == null) {
         return;
      }
      if (!mBusy.compareAndSet(false, true)) {
         return;
      }
      try {
         Class<?> inputCls = Class.forName("com.google.mlkit.vision.common.InputImage");
         Method fromImg = inputCls.getMethod("fromMediaImage", Image.class, int.class);
         Object inputImage = fromImg.invoke(null, mediaImage, rotationDeg);
         int w = mediaImage.getWidth();
         int h = mediaImage.getHeight();
         int effW = (rotationDeg == 90 || rotationDeg == 270) ? h : w;
         int effH = (rotationDeg == 90 || rotationDeg == 270) ? w : h;
         runPipelines(inputImage, effW, effH, mode);
      } catch (Throwable t) {
         finishError("MLKit MediaImage error: " + unwrapError(t));
      }
   }

   private void runPipelines(final Object inputImage, final int imgW, final int imgH, final int mode) {
      final boolean needBar = (mode == 1 || mode == 2 || mode == 3 || mode == 5);
      final boolean needOcr = (mode == 4 || mode == 5);
      mExecutor.execute(new Runnable() {
         @Override public void run() {
            try {
               final JSONObject root = new JSONObject();
               root.put("barcodes", new JSONArray());
               root.put("ocr", new JSONObject());
               if (needBar)
                  startBarcode(inputImage, root, needOcr, imgW, imgH, mode);
               else if (needOcr)
                  startOcr(inputImage, root, imgW, imgH);
               else
                  finishResult(root);
            } catch (Throwable t) {
               finishError(unwrapError(t));
            }
         }
      });
   }

   private void startBarcode(final Object inputImage, final JSONObject root, final boolean needOcr,
         final int imgW, final int imgH, final int mode) throws Exception {
      Class<?> inputCls = Class.forName("com.google.mlkit.vision.common.InputImage");
      Class<?> ifaceCls = Class.forName("com.google.mlkit.vision.barcode.BarcodeScanner");
      Object client = getBarcodeClient();
      Method process = ifaceCls.getMethod("process", inputCls);
      Object task = process.invoke(client, inputImage);
      whenSuccess(task, new ValueHandler() {
         @Override public void on(Object value) {
            try {
               @SuppressWarnings("unchecked")
               List<Object> barcodes = (List<Object>) value;
               root.put("barcodes", serializeBarcodes(barcodes, imgW, imgH, mode));
               if (needOcr)
                  startOcr(inputImage, root, imgW, imgH);
               else
                  finishResult(root);
            } catch (Throwable t) {
               finishError(unwrapError(t));
            }
         }
      });
      whenFailure(task, new ErrorHandler() {
         @Override public void on(Throwable error) {
            String message = error == null ? "barcode failed" : error.getMessage();
            try {
               root.put("barcodeError", message);
               if (needOcr)
                  startOcr(inputImage, root, imgW, imgH);
               else
                  finishError(message);
            } catch (Throwable t) {
               finishError(message);
            }
         }
      });
   }

   private void startOcr(final Object inputImage, final JSONObject root, final int imgW, final int imgH) throws Exception {
      Class<?> inputCls = Class.forName("com.google.mlkit.vision.common.InputImage");
      Class<?> ifaceCls = Class.forName("com.google.mlkit.vision.text.TextRecognizer");
      Object client = getTextClient();
      Method process = ifaceCls.getMethod("process", inputCls);
      Object task = process.invoke(client, inputImage);
      whenSuccess(task, new ValueHandler() {
         @Override public void on(Object value) {
            try {
               root.put("ocr", serializeText(value, imgW, imgH));
               finishResult(root);
            } catch (Throwable t) {
               finishError(unwrapError(t));
            }
         }
      });
      whenFailure(task, new ErrorHandler() {
         @Override public void on(Throwable error) {
            String message = error == null ? "ocr failed" : error.getMessage();
            try {
               root.put("ocrError", message);
            } catch (Throwable ignored) {
            }
            JSONArray bars = root.optJSONArray("barcodes");
            if (bars != null && bars.length() > 0)
               finishResult(root);
            else
               finishError(message);
         }
      });
   }

   private interface ValueHandler { void on(Object value); }
   private interface ErrorHandler { void on(Throwable error); }

   private void whenSuccess(Object task, final ValueHandler handler) throws Exception {
      final Class<?> iface = Class.forName("com.google.android.gms.tasks.OnSuccessListener");
      Object proxy = Proxy.newProxyInstance(iface.getClassLoader(), new Class<?>[] { iface },
         new InvocationHandler() {
            @Override public Object invoke(Object proxy, Method method, Object[] args) {
               if ("onSuccess".equals(method.getName())) {
                  handler.on(args == null || args.length == 0 ? null : args[0]);
                  return null;
               }
               return objectResult(proxy, method, args);
            }
         });
      Class<?> taskCls = Class.forName("com.google.android.gms.tasks.Task");
      taskCls.getMethod("addOnSuccessListener", Executor.class, iface).invoke(task, mExecutor, proxy);
   }

   private void whenFailure(Object task, final ErrorHandler handler) throws Exception {
      final Class<?> iface = Class.forName("com.google.android.gms.tasks.OnFailureListener");
      Object proxy = Proxy.newProxyInstance(iface.getClassLoader(), new Class<?>[] { iface },
         new InvocationHandler() {
            @Override public Object invoke(Object proxy, Method method, Object[] args) {
               if ("onFailure".equals(method.getName())) {
                  Throwable err = null;
                  if (args != null && args.length > 0 && args[0] instanceof Throwable)
                     err = (Throwable) args[0];
                  handler.on(err);
                  return null;
               }
               return objectResult(proxy, method, args);
            }
         });
      Class<?> taskCls = Class.forName("com.google.android.gms.tasks.Task");
      taskCls.getMethod("addOnFailureListener", Executor.class, iface).invoke(task, mExecutor, proxy);
   }

   private boolean claimDone() {
      return mBusy.compareAndSet(true, false);
   }

   private void finishResult(JSONObject root) {
      if (!claimDone())
         return;
      recycleBitmap();
      JSONArray b = root.optJSONArray("barcodes");
      JSONObject o = root.optJSONObject("ocr");
      int bc = (b == null) ? 0 : b.length();
      int ob = (o == null || o.optJSONArray("blocks") == null) ? 0 : o.optJSONArray("blocks").length();
      if (mFrameCount <= 3 || bc > 0 || ob > 0) {
         Log.i("NeoVisionDiag", "Bridge.finishResult #" + mFrameCount + " barcodes=" + bc + " ocrBlocks=" + ob);
      }
      if (mListener != null)
         mListener.onVisionResult(root.toString());
   }

   private static Object objectResult(Object proxy, Method method, Object[] args) {
      String name = method.getName();
      if ("hashCode".equals(name))
         return Integer.valueOf(System.identityHashCode(proxy));
      if ("equals".equals(name))
         return Boolean.valueOf(args != null && args.length > 0 && proxy == args[0]);
      if ("toString".equals(name))
         return "NeoUIVisionListener";
      return null;
   }

   private void finishError(String message) {
      if (!claimDone())
         return;
      recycleBitmap();
      String text = message == null ? "vision failed" : message;
      Log.e("NeoVisionDiag", "Bridge.finishError: " + text);
      if (mListener != null)
         mListener.onVisionError(text);
   }

   private void recycleBitmap() {
      if (mRecycle != null) {
         mRecycle.recycle();
         mRecycle = null;
      }
   }

   private JSONArray serializeBarcodes(List<Object> barcodes, int imgW, int imgH, int mode) throws Exception {
      JSONArray arr = new JSONArray();
      if (barcodes == null) return arr;
      float fw = Math.max(1.0f, (float) imgW);
      float fh = Math.max(1.0f, (float) imgH);
      for (Object bc : barcodes) {
         int fmt = (Integer) bc.getClass().getMethod("getFormat").invoke(bc);
         if (mode == 1 && fmt != 256) continue; // vmQRCode: apenas FORMAT_QR_CODE (256)
         if (mode == 2 && fmt == 256) continue; // vmBarcode: exclui QR

         String raw = (String) bc.getClass().getMethod("getRawValue").invoke(bc);
         String disp = (String) bc.getClass().getMethod("getDisplayValue").invoke(bc);
         Rect box = (Rect) bc.getClass().getMethod("getBoundingBox").invoke(bc);
         Point[] pts = (Point[]) bc.getClass().getMethod("getCornerPoints").invoke(bc);

         JSONObject o = new JSONObject();
         o.put("raw", raw != null ? raw : "");
         o.put("display", disp != null ? disp : "");
         o.put("fmt", fmt);
         if (box != null) {
            JSONArray r = new JSONArray();
            r.put(box.left / fw);
            r.put(box.top / fh);
            r.put(box.right / fw);
            r.put(box.bottom / fh);
            o.put("rect", r);
         }
         if (pts != null && pts.length > 0) {
            JSONArray c = new JSONArray();
            for (Point p : pts) {
               c.put(p.x / fw);
               c.put(p.y / fh);
            }
            o.put("corners", c);
         }
         arr.put(o);
      }
      return arr;
   }

   private JSONObject serializeText(Object textObj, int imgW, int imgH) throws Exception {
      JSONObject out = new JSONObject();
      if (textObj == null) return out;
      float fw = Math.max(1.0f, (float) imgW);
      float fh = Math.max(1.0f, (float) imgH);

      String full = (String) textObj.getClass().getMethod("getText").invoke(textObj);
      out.put("text", full != null ? full : "");

      @SuppressWarnings("unchecked")
      List<Object> blocks = (List<Object>) textObj.getClass().getMethod("getTextBlocks").invoke(textObj);
      JSONArray bArr = new JSONArray();
      if (blocks != null) {
         for (Object blk : blocks) {
            JSONObject bo = new JSONObject();
            String bTxt = (String) blk.getClass().getMethod("getText").invoke(blk);
            Rect box = (Rect) blk.getClass().getMethod("getBoundingBox").invoke(blk);
            bo.put("text", bTxt != null ? bTxt : "");
            if (box != null) {
               JSONArray r = new JSONArray();
               r.put(box.left / fw);
               r.put(box.top / fh);
               r.put(box.right / fw);
               r.put(box.bottom / fh);
               bo.put("rect", r);
            }
            @SuppressWarnings("unchecked")
            List<Object> lines = (List<Object>) blk.getClass().getMethod("getLines").invoke(blk);
            JSONArray lArr = new JSONArray();
            if (lines != null) {
               for (Object ln : lines) {
                  JSONObject lo = new JSONObject();
                  String lTxt = (String) ln.getClass().getMethod("getText").invoke(ln);
                  Rect lBox = (Rect) ln.getClass().getMethod("getBoundingBox").invoke(ln);
                  lo.put("text", lTxt != null ? lTxt : "");
                  if (lBox != null) {
                     JSONArray lr = new JSONArray();
                     lr.put(lBox.left / fw);
                     lr.put(lBox.top / fh);
                     lr.put(lBox.right / fw);
                     lr.put(lBox.bottom / fh);
                     lo.put("rect", lr);
                  }
                  lArr.put(lo);
               }
            }
            bo.put("lines", lArr);
            bArr.put(bo);
         }
      }
      out.put("blocks", bArr);
      return out;
   }

   public void close() {
      try {
         if (mBarcodeClient != null) {
            mBarcodeClient.getClass().getMethod("close").invoke(mBarcodeClient);
            mBarcodeClient = null;
         }
      } catch (Throwable ignored) {}
      try {
         if (mTextClient != null) {
            mTextClient.getClass().getMethod("close").invoke(mTextClient);
            mTextClient = null;
         }
      } catch (Throwable ignored) {}
      mExecutor.shutdownNow();
   }
}
