package com.sushil.simplecamera;

import android.Manifest;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.ContentValues;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Rect;
import android.graphics.SurfaceTexture;
import android.hardware.camera2.*;
import android.hardware.camera2.params.StreamConfigurationMap;
import android.media.Image;
import android.graphics.ImageFormat;
import android.media.ImageReader;
import android.media.MediaRecorder;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Environment;
import android.os.ParcelFileDescriptor;
import android.provider.MediaStore;
import android.util.Range;
import android.util.Size;
import android.view.Gravity;
import android.view.Surface;
import android.view.TextureView;
import android.view.View;
import android.view.WindowManager;
import android.view.animation.ScaleAnimation;
import android.widget.*;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.text.SimpleDateFormat;
import java.util.*;

public class MainActivity extends Activity implements TextureView.SurfaceTextureListener {
    private static final int REQ_CAMERA=10, REQ_AUDIO=11;
    private static final String[] MODES={"Night","Portrait","Photo","Video","Pro","Pro Video","Food","Slow Motion","Hyperlapse","Panorama"};
    private final Handler main=new Handler();
    private HandlerThread thread;
    private Handler worker;
    private CameraManager manager;
    private CameraDevice device;
    private CameraCaptureSession session;
    private CaptureRequest.Builder previewRequest;
    private ImageReader reader;
    private MediaRecorder recorder;
    private ParcelFileDescriptor videoFd;
    private Uri videoUri;
    private TextureView texture;
    private TextView resolution, flash, cameraSwitch, shutter, state;
    private LinearLayout modeStrip;
    private SeekBar zoomBar;
    private String cameraId;
    private CameraCharacteristics chars;
    private StreamConfigurationMap map;
    private Size photoSize, videoSize, previewSize;
    private List<Size> photos=new ArrayList<>(), videos=new ArrayList<>();
    private int facing=CameraCharacteristics.LENS_FACING_BACK;
    private boolean videoMode=false, recording=false, flashOn=false, opening=false;
    private float zoom=1f;
    private int fallbackZoomMax=1;

    @Override public void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().setStatusBarColor(Color.BLACK);
        getWindow().setNavigationBarColor(Color.BLACK);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        manager=(CameraManager)getSystemService(Context.CAMERA_SERVICE);
        buildUi();
        thread=new HandlerThread("Camera2Worker"); thread.start(); worker=new Handler(thread.getLooper());
        if(checkSelfPermission(Manifest.permission.CAMERA)==PackageManager.PERMISSION_GRANTED) startCamera();
        else requestPermissions(new String[]{Manifest.permission.CAMERA},REQ_CAMERA);
    }

    private void buildUi() {
        FrameLayout root=new FrameLayout(this); root.setBackgroundColor(Color.BLACK);
        texture=new TextureView(this); texture.setSurfaceTextureListener(this);
        root.addView(texture,new FrameLayout.LayoutParams(-1,-1));
        LinearLayout top=new LinearLayout(this); top.setGravity(Gravity.CENTER_VERTICAL); top.setPadding(dp(12),dp(12),dp(12),dp(8));
        top.setBackgroundColor(0x77000000);
        FrameLayout.LayoutParams tp=new FrameLayout.LayoutParams(-1,dp(58),Gravity.TOP); tp.topMargin=dp(24); root.addView(top,tp);
        flash=button("Flash"); flash.setOnClickListener(v->toggleFlash()); top.addView(flash,new LinearLayout.LayoutParams(0,-1,1));
        resolution=button("Loading"); resolution.setOnClickListener(v->pickResolution()); top.addView(resolution,new LinearLayout.LayoutParams(0,-1,2));
        TextView settings=button("Settings"); settings.setOnClickListener(v->toast("Settings coming soon")); top.addView(settings,new LinearLayout.LayoutParams(0,-1,1));
        cameraSwitch=button("Switch"); cameraSwitch.setOnClickListener(v->switchCamera()); top.addView(cameraSwitch,new LinearLayout.LayoutParams(0,-1,1));

        LinearLayout bottom=new LinearLayout(this); bottom.setOrientation(LinearLayout.VERTICAL);
        bottom.setPadding(dp(12),dp(8),dp(12),dp(18)); bottom.setBackgroundColor(0xCC080808);
        FrameLayout.LayoutParams bp=new FrameLayout.LayoutParams(-1,-2,Gravity.BOTTOM); root.addView(bottom,bp);
        LinearLayout zoomRow=new LinearLayout(this); zoomRow.setGravity(Gravity.CENTER_VERTICAL);
        TextView zoomText=label("1.0x",13,Color.WHITE); zoomRow.addView(zoomText,new LinearLayout.LayoutParams(dp(48),dp(35)));
        zoomBar=new SeekBar(this); zoomBar.setMax(100); zoomBar.setProgress(0);
        zoomBar.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener(){
            public void onProgressChanged(SeekBar s,int p,boolean user){ if(user){ float max=getMaxZoom(); float z=1f+(max-1f)*p/100f; zoom=z; zoomText.setText(String.format(Locale.US,"%.1fx",z)); applyZoom(); } }
            public void onStartTrackingTouch(SeekBar s){}
            public void onStopTrackingTouch(SeekBar s){}
        });
        zoomRow.addView(zoomBar,new LinearLayout.LayoutParams(0,dp(35),1)); bottom.addView(zoomRow);
        modeStrip=new LinearLayout(this); modeStrip.setGravity(Gravity.CENTER); modeStrip.setOrientation(LinearLayout.HORIZONTAL);
        HorizontalScrollView hsv=new HorizontalScrollView(this); hsv.setHorizontalScrollBarEnabled(false); hsv.addView(modeStrip);
        bottom.addView(hsv,new LinearLayout.LayoutParams(-1,dp(52)));
        for(String name:MODES){
            TextView item=label(name,13,Color.LTGRAY); item.setGravity(Gravity.CENTER); item.setPadding(dp(10),0,dp(10),0);
            item.setOnClickListener(v->selectMode(name,item)); modeStrip.addView(item,new LinearLayout.LayoutParams(-2,-1));
        }
        LinearLayout controls=new LinearLayout(this); controls.setGravity(Gravity.CENTER); controls.setPadding(0,dp(6),0,0);
        shutter=new TextView(this); shutter.setText("●"); shutter.setTextSize(48); shutter.setTextColor(0xFFFFD66B); shutter.setGravity(Gravity.CENTER);
        shutter.setOnClickListener(v->onShutter()); controls.addView(shutter,new LinearLayout.LayoutParams(dp(88),dp(76)));
        state=label("PHOTO",11,Color.WHITE); state.setGravity(Gravity.CENTER); controls.addView(state,new LinearLayout.LayoutParams(dp(70),dp(48)));
        bottom.addView(controls);
        setContentView(root);
        selectMode("Photo",null);
    }

    private TextView button(String s){ TextView t=label(s,13,Color.WHITE); t.setGravity(Gravity.CENTER); return t; }
    private TextView label(String s,int size,int color){ TextView t=new TextView(this); t.setText(s); t.setTextSize(size); t.setTextColor(color); t.setGravity(Gravity.CENTER); return t; }
    private int dp(float v){return (int)(v*getResources().getDisplayMetrics().density+.5f);}
    private void toast(String s){Toast.makeText(this,s,Toast.LENGTH_SHORT).show();}

    private void selectMode(String name,TextView tapped){
        if(!name.equals("Photo")&&!name.equals("Video")){toast("Coming Soon");return;}
        videoMode=name.equals("Video");
        if(map!=null) previewSize=choosePreviewSize(videoMode?videoSize:photoSize);
        state.setText(videoMode?"VIDEO":"PHOTO");
        for(int i=0;i<modeStrip.getChildCount();i++){
            View v=modeStrip.getChildAt(i);
            if(v instanceof TextView){ TextView t=(TextView)v; boolean selected=t.getText().toString().equals(name); t.setTextColor(selected?0xFFFFD66B:Color.LTGRAY); t.setTypeface(null,selected?1:0); if(selected){ScaleAnimation a=new ScaleAnimation(.88f,1f,.88f,1f,1,0.5f,1,0.5f);a.setDuration(180);t.startAnimation(a);} }
        }
        if(device!=null) configureSession();
        updateResolutionLabel();
    }

    private void startCamera(){
        if(isFinishing()||checkSelfPermission(Manifest.permission.CAMERA)!=PackageManager.PERMISSION_GRANTED||!texture.isAvailable())return;
        worker.post(()->{
            try{
                if(opening||device!=null)return;
                cameraId=findCameraId(facing);
                if(cameraId==null){main.post(()->toast("No camera available"));return;}
                chars=manager.getCameraCharacteristics(cameraId);
                map=chars.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP);
                if(map==null)throw new IllegalStateException("Camera has no stream map");
                photos=sorted(map.getOutputSizes(ImageFormat.JPEG));
                Size[] vs=map.getOutputSizes(MediaRecorder.class);
                if(vs==null||vs.length==0)vs=map.getOutputSizes(SurfaceTexture.class);
                videos=sorted(vs);
                if(photos.isEmpty()||videos.isEmpty())throw new IllegalStateException("No supported capture streams");
                photoSize=photos.get(0); videoSize=chooseVideoSize();
                previewSize=choosePreviewSize(videoMode?videoSize:photoSize);
                zoom=1f; flashOn=false;
                reader=ImageReader.newInstance(photoSize.getWidth(),photoSize.getHeight(),ImageFormat.JPEG,2);
                reader.setOnImageAvailableListener(r->saveImage(r),worker);
                opening=true;
                manager.openCamera(cameraId,new CameraDevice.StateCallback(){
                    @Override public void onOpened(CameraDevice c){device=c;opening=false;main.post(()->{zoomBar.setProgress(0);updateResolutionLabel();});configureSession();}
                    @Override public void onDisconnected(CameraDevice c){c.close();device=null;opening=false;}
                    @Override public void onError(CameraDevice c,int e){c.close();device=null;opening=false;main.post(()->toast("Camera error: "+e));}
                },worker);
            }catch(Exception e){opening=false;main.post(()->toast("Camera: "+e.getMessage()));}
        });
    }

    private String findCameraId(int wanted)throws CameraAccessException{
        String fallback=null;
        for(String id:manager.getCameraIdList()){
            CameraCharacteristics c=manager.getCameraCharacteristics(id);
            Integer f=c.get(CameraCharacteristics.LENS_FACING);
            if(f!=null&&f==wanted)return id;
            if(fallback==null)fallback=id;
        }
        return fallback;
    }

    private List<Size> sorted(Size[] input){
        List<Size> out=new ArrayList<>(); if(input!=null)out.addAll(Arrays.asList(input));
        out.sort((a,b)->Long.compare((long)b.getWidth()*b.getHeight(),(long)a.getWidth()*a.getHeight()));
        return out;
    }
    private Size chooseVideoSize(){ for(Size s:videos)if(s.getWidth()<=3840&&s.getHeight()<=2160)return s; return videos.get(0); }
    private Size choosePreviewSize(Size target){
        Size[] choices=map.getOutputSizes(SurfaceTexture.class);
        if(choices==null||choices.length==0)return target;
        double ratio=(double)target.getWidth()/target.getHeight();
        Size best=choices[0]; double score=Double.MAX_VALUE;
        for(Size s:choices){double d=Math.abs((double)s.getWidth()/s.getHeight()-ratio)+Math.abs(s.getWidth()-1280)/100000.0;if(d<score){score=d;best=s;}}
        return best;
    }

    private void configureSession(){
        if(device==null||!texture.isAvailable())return;
        try{
            if(session!=null){session.close();session=null;}
            SurfaceTexture st=texture.getSurfaceTexture(); st.setDefaultBufferSize(previewSize.getWidth(),previewSize.getHeight());
            Surface preview=new Surface(st);
            List<Surface> outputs=new ArrayList<>();outputs.add(preview);
            if(videoMode&&recording&&recorder!=null)outputs.add(recorder.getSurface());
            else outputs.add(reader.getSurface());
            device.createCaptureSession(outputs,new CameraCaptureSession.StateCallback(){
                public void onConfigured(CameraCaptureSession s){
                    session=s;
                    try{
                        int template=videoMode&&recording?CameraDevice.TEMPLATE_RECORD:CameraDevice.TEMPLATE_PREVIEW;
                        previewRequest=device.createCaptureRequest(template);previewRequest.addTarget(preview);
                        if(videoMode&&recording)previewRequest.addTarget(recorder.getSurface());
                        previewRequest.set(CaptureRequest.CONTROL_MODE,CameraMetadata.CONTROL_MODE_AUTO);
                        previewRequest.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE);
                        applyZoomTo(previewRequest);
                        s.setRepeatingRequest(previewRequest.build(),null,worker);
                    }catch(Exception e){main.post(()->toast("Preview: "+e.getMessage()));}
                }
                public void onConfigureFailed(CameraCaptureSession s){main.post(()->toast("Camera stream setup failed"));}
            },worker);
        }catch(Exception e){main.post(()->toast("Session: "+e.getMessage()));}
    }

    private void onShutter(){
        if(device==null){toast("Camera is not ready");return;}
        if(videoMode){if(recording)stopRecording();else startRecording();}
        else capturePhoto();
    }

    private void capturePhoto(){
        worker.post(()->{
            try{
                CaptureRequest.Builder b=device.createCaptureRequest(CameraDevice.TEMPLATE_STILL_CAPTURE);
                b.addTarget(reader.getSurface());b.set(CaptureRequest.CONTROL_MODE,CameraMetadata.CONTROL_MODE_AUTO);
                b.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE);
                applyZoomTo(b);
                if(flashOn&&Boolean.TRUE.equals(chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE)))b.set(CaptureRequest.FLASH_MODE,CaptureRequest.FLASH_MODE_SINGLE);
                session.capture(b.build(),new CameraCaptureSession.CaptureCallback(){
                    @Override public void onCaptureCompleted(CameraCaptureSession s,CaptureRequest r,TotalCaptureResult result){main.post(()->animateShutter());}
                },worker);
            }catch(Exception e){main.post(()->toast("Capture failed: "+e.getMessage()));}
        });
    }

    private void saveImage(ImageReader r){
        Image image=null;
        try{
            image=r.acquireNextImage();if(image==null)return;
            ByteBuffer buffer=image.getPlanes()[0].getBuffer();byte[] data=new byte[buffer.remaining()];buffer.get(data);
            ContentValues v=new ContentValues();v.put(MediaStore.Images.Media.DISPLAY_NAME,stamp()+".jpg");v.put(MediaStore.Images.Media.MIME_TYPE,"image/jpeg");v.put(MediaStore.MediaColumns.RELATIVE_PATH,Environment.DIRECTORY_DCIM+"/SimpleCamera");
            Uri uri=getContentResolver().insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI,v);
            if(uri!=null){try(OutputStream out=getContentResolver().openOutputStream(uri)){if(out!=null)out.write(data);}main.post(()->toast("Photo saved"));}
        }catch(Exception e){main.post(()->toast("Save failed: "+e.getMessage()));}
        finally{if(image!=null)image.close();}
    }

    private void startRecording(){
        if(checkSelfPermission(Manifest.permission.RECORD_AUDIO)!=PackageManager.PERMISSION_GRANTED){requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO},REQ_AUDIO);return;}
        worker.post(()->{
            try{
                ContentValues v=new ContentValues();v.put(MediaStore.Video.Media.DISPLAY_NAME,stamp()+".mp4");v.put(MediaStore.Video.Media.MIME_TYPE,"video/mp4");v.put(MediaStore.MediaColumns.RELATIVE_PATH,Environment.DIRECTORY_DCIM+"/SimpleCamera");v.put(MediaStore.MediaColumns.IS_PENDING,1);
                videoUri=getContentResolver().insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI,v);
                if(videoUri==null)throw new IllegalStateException("Cannot create video file");
                videoFd=getContentResolver().openFileDescriptor(videoUri,"w");
                recorder=new MediaRecorder();recorder.setAudioSource(MediaRecorder.AudioSource.MIC);recorder.setVideoSource(MediaRecorder.VideoSource.SURFACE);
                recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4);recorder.setVideoEncoder(MediaRecorder.VideoEncoder.H264);recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC);
                recorder.setVideoSize(videoSize.getWidth(),videoSize.getHeight());recorder.setVideoFrameRate(30);recorder.setVideoEncodingBitRate(Math.max(8_000_000,videoSize.getWidth()*videoSize.getHeight()*5));
                recorder.setOutputFile(videoFd.getFileDescriptor());recorder.prepare();
                if(session!=null){session.close();session=null;}
                SurfaceTexture st=texture.getSurfaceTexture();st.setDefaultBufferSize(previewSize.getWidth(),previewSize.getHeight());Surface preview=new Surface(st);Surface rec=recorder.getSurface();
                device.createCaptureSession(Arrays.asList(preview,rec),new CameraCaptureSession.StateCallback(){
                    public void onConfigured(CameraCaptureSession s){
                        try{session=s;CaptureRequest.Builder b=device.createCaptureRequest(CameraDevice.TEMPLATE_RECORD);b.addTarget(preview);b.addTarget(rec);b.set(CaptureRequest.CONTROL_MODE,CameraMetadata.CONTROL_MODE_AUTO);b.set(CaptureRequest.CONTROL_AF_MODE,CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_VIDEO);applyZoomTo(b);s.setRepeatingRequest(b.build(),null,worker);recorder.start();recording=true;main.post(()->{shutter.setText("■");state.setText("RECORDING");});}
                        catch(Exception e){main.post(()->toast("Record start failed: "+e.getMessage()));releaseRecorder(true);}
                    }
                    public void onConfigureFailed(CameraCaptureSession s){main.post(()->toast("Video stream setup failed"));releaseRecorder(true);}
                },worker);
            }catch(Exception e){main.post(()->toast("Video: "+e.getMessage()));releaseRecorder(true);}
        });
    }

    private void stopRecording(){
        worker.post(()->{
            try{if(recorder!=null){recorder.stop();} }catch(Exception ignored){}
            releaseRecorder(false);
            if(videoUri!=null){ContentValues v=new ContentValues();v.put(MediaStore.MediaColumns.IS_PENDING,0);getContentResolver().update(videoUri,v,null,null);}
            recording=false;main.post(()->{shutter.setText("●");state.setText("VIDEO");toast("Video saved");});configureSession();
        });
    }
    private void releaseRecorder(boolean delete){
        try{if(recorder!=null){recorder.reset();recorder.release();}}catch(Exception ignored){}recorder=null;
        try{if(videoFd!=null)videoFd.close();}catch(Exception ignored){}videoFd=null;
        if(delete&&videoUri!=null){try{getContentResolver().delete(videoUri,null,null);}catch(Exception ignored){}}
        if(delete){videoUri=null;recording=false;}
    }

    private void pickResolution(){
        List<Size> list=videoMode?videos:photos;if(list.isEmpty())return;
        String[] labels=new String[list.size()];for(int i=0;i<list.size();i++){Size s=list.get(i);labels[i]=s.getWidth()+" × "+s.getHeight();}
        new AlertDialog.Builder(this).setTitle(videoMode?"Video resolution":"Photo resolution").setItems(labels,(d,which)->{
            if(videoMode)videoSize=list.get(which);else photoSize=list.get(which);
            if(!videoMode){worker.post(()->{if(reader!=null)reader.close();reader=ImageReader.newInstance(photoSize.getWidth(),photoSize.getHeight(),ImageFormat.JPEG,2);reader.setOnImageAvailableListener(this::saveImage,worker);previewSize=choosePreviewSize(photoSize);configureSession();});}
            else{worker.post(()->{previewSize=choosePreviewSize(videoSize);configureSession();});}
            updateResolutionLabel();
        }).show();
    }
    private void updateResolutionLabel(){main.post(()->{Size s=videoMode?videoSize:photoSize;if(s!=null)resolution.setText(s.getWidth()+"×"+s.getHeight());});}

    private void toggleFlash(){
        if(chars==null||!Boolean.TRUE.equals(chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE))){toast("Flash unavailable");return;}
        flashOn=!flashOn;flash.setText(flashOn?"Flash On":"Flash");if(previewRequest!=null)worker.post(()->{try{previewRequest.set(CaptureRequest.FLASH_MODE,flashOn?CaptureRequest.FLASH_MODE_TORCH:CaptureRequest.FLASH_MODE_OFF);session.setRepeatingRequest(previewRequest.build(),null,worker);}catch(Exception ignored){}});
    }
    private float getMaxZoom(){
        if(chars==null)return 1f;
        if(android.os.Build.VERSION.SDK_INT>=30){Range<Float> r=chars.get(CameraCharacteristics.CONTROL_ZOOM_RATIO_RANGE);if(r!=null)return Math.max(1f,r.getUpper());}
        Float z=chars.get(CameraCharacteristics.SCALER_AVAILABLE_MAX_DIGITAL_ZOOM);return z==null?1f:Math.max(1f,z);
    }
    private void applyZoom(){if(previewRequest!=null)worker.post(()->{try{applyZoomTo(previewRequest);session.setRepeatingRequest(previewRequest.build(),null,worker);}catch(Exception ignored){}});}
    private void applyZoomTo(CaptureRequest.Builder b){
        if(android.os.Build.VERSION.SDK_INT>=30){try{b.set(CaptureRequest.CONTROL_ZOOM_RATIO,zoom);return;}catch(Exception ignored){}}
        if(chars==null)return;Rect r=chars.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);if(r==null)return;
        int w=(int)(r.width()/zoom),h=(int)(r.height()/zoom),l=(r.width()-w)/2,t=(r.height()-h)/2;
        b.set(CaptureRequest.SCALER_CROP_REGION,new Rect(r.left+l,r.top+t,r.left+l+w,r.top+t+h));
    }

    private void switchCamera(){
        if(recording){toast("Stop recording first");return;}
        worker.post(()->{closeCameraObjects();facing=facing==CameraCharacteristics.LENS_FACING_BACK?CameraCharacteristics.LENS_FACING_FRONT:CameraCharacteristics.LENS_FACING_BACK;main.post(()->{zoomBar.setProgress(0);});startCamera();});
    }
    private void closeCameraObjects(){
        try{if(session!=null)session.close();}catch(Exception ignored){}session=null;
        try{if(device!=null)device.close();}catch(Exception ignored){}device=null;opening=false;
        try{if(reader!=null)reader.close();}catch(Exception ignored){}reader=null;
    }
    private String stamp(){return new SimpleDateFormat("yyyyMMdd_HHmmss",Locale.US).format(new Date());}

    private void animateShutter(){ScaleAnimation a=new ScaleAnimation(1f,.84f,1f,.84f,1,0.5f,1,0.5f);a.setDuration(90);a.setRepeatMode(ScaleAnimation.REVERSE);a.setRepeatCount(1);shutter.startAnimation(a);}
    @Override public void onRequestPermissionsResult(int r,String[] p,int[] g){
        super.onRequestPermissionsResult(r,p,g);
        if(r==REQ_CAMERA){if(g.length>0&&g[0]==PackageManager.PERMISSION_GRANTED)startCamera();else toast("Camera permission is required");}
        if(r==REQ_AUDIO){if(g.length>0&&g[0]==PackageManager.PERMISSION_GRANTED)startRecording();else toast("Microphone permission is needed for video audio");}
    }
    @Override protected void onResume(){super.onResume();if(worker!=null&&device==null&&checkSelfPermission(Manifest.permission.CAMERA)==PackageManager.PERMISSION_GRANTED&&texture!=null&&texture.isAvailable())startCamera();}
    @Override protected void onPause(){if(recording)stopRecording();worker.post(this::closeCameraObjects);super.onPause();}
    @Override protected void onDestroy(){worker.post(this::closeCameraObjects);if(thread!=null)thread.quitSafely();super.onDestroy();}
    @Override public void onSurfaceTextureAvailable(SurfaceTexture s,int w,int h){startCamera();}
    @Override public void onSurfaceTextureSizeChanged(SurfaceTexture s,int w,int h){}
    @Override public boolean onSurfaceTextureDestroyed(SurfaceTexture s){return true;}
    @Override public void onSurfaceTextureUpdated(SurfaceTexture s){}
}
