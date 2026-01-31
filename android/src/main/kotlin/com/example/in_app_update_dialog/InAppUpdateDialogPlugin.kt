package com.example.in_app_update_dialog

import android.app.Activity
import android.content.Intent
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManager
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry

import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import io.flutter.plugin.common.EventChannel.StreamHandler

/** InAppUpdateDialogPlugin */
class InAppUpdateDialogPlugin : FlutterPlugin, MethodCallHandler, ActivityAware, PluginRegistry.ActivityResultListener, StreamHandler {
    private lateinit var channel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private lateinit var appUpdateManager: AppUpdateManager
    private var activity: Activity? = null
    private var cachedAppUpdateInfo: AppUpdateInfo? = null

    private var pendingResult: Result? = null
    private val REQUEST_CODE_UPDATE = 3211

    private var eventSink: EventSink? = null
    private val installStateUpdatedListener = InstallStateUpdatedListener { state ->
        val stateMap = mapOf(
            "installStatus" to state.installStatus(),
            "bytesDownloaded" to state.bytesDownloaded(),
            "totalBytesToDownload" to state.totalBytesToDownload(),
            "installErrorCode" to state.installErrorCode()
        )
        activity?.runOnUiThread {
            eventSink?.success(stateMap)
        }
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "in_app_update_dialog")
        channel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "in_app_update_dialog/stream")
        eventChannel.setStreamHandler(this)

        appUpdateManager = AppUpdateManagerFactory.create(flutterPluginBinding.applicationContext)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${android.os.Build.VERSION.RELEASE}")
            }
            "checkForUpdate" -> {
                checkForUpdate(result)
            }
            "startUpdate" -> {
                val appUpdateType = call.argument<Int>("appUpdateType") ?: AppUpdateType.FLEXIBLE
                startUpdate(appUpdateType, result)
            }
            "completeUpdate" -> {
                completeUpdate(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun checkForUpdate(result: Result) {
        val appUpdateInfoTask = appUpdateManager.appUpdateInfo
        appUpdateInfoTask.addOnSuccessListener { appUpdateInfo ->
            cachedAppUpdateInfo = appUpdateInfo
            val infoMap = mapOf(
                "updateAvailability" to appUpdateInfo.updateAvailability(),
                "immediateUpdateAllowed" to (appUpdateInfo.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE 
                        && appUpdateInfo.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)),
                "flexibleUpdateAllowed" to (appUpdateInfo.updateAvailability() == UpdateAvailability.UPDATE_AVAILABLE 
                        && appUpdateInfo.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE)),
                "availableVersionCode" to appUpdateInfo.availableVersionCode(),
                "clientVersionStalenessDays" to appUpdateInfo.clientVersionStalenessDays(),
                "installStatus" to appUpdateInfo.installStatus(),
                "packageName" to appUpdateInfo.packageName()
            )
            result.success(infoMap)
        }.addOnFailureListener {
            result.error("CHECK_UPDATE_FAILED", it.message, null)
        }
    }

    private fun startUpdate(appUpdateType: Int, result: Result) {
        if (activity == null) {
            result.error("NO_ACTIVITY", "Cannot start update without an activity", null)
            return
        }

        if (cachedAppUpdateInfo == null) {
            // Try to refetch or error out. For now, let's strictly require checkForUpdate first or fetch it again.
            // But usually the flow is check -> start.
            // If we don't have it, let's fetch it quickly? 
            // Better to rely on the user having called checkForUpdate, 
            // OR we can just fetch it here.
            appUpdateManager.appUpdateInfo.addOnSuccessListener { info ->
                cachedAppUpdateInfo = info
                startUpdateFlow(info, appUpdateType, result)
            }.addOnFailureListener { 
                result.error("FETCH_INFO_FAILED", "Failed to fetch update info before starting update", null)
            }
        } else {
            startUpdateFlow(cachedAppUpdateInfo!!, appUpdateType, result)
        }
    }

    private fun startUpdateFlow(appUpdateInfo: AppUpdateInfo, appUpdateType: Int, result: Result) {
        try {
             if (pendingResult != null) {
                result.error("ALREADY_IN_PROGRESS", "An update flow is already in progress", null)
                return
            }
            
            pendingResult = result
            // We use the common AppUpdateOptions way
            val options = AppUpdateOptions.newBuilder(appUpdateType).build()
            
            val started = appUpdateManager.startUpdateFlowForResult(
                appUpdateInfo,
                activity!!,
                options,
                REQUEST_CODE_UPDATE
            )
            
            if (!started) {
                pendingResult = null
                result.error("START_FAILED", "Failed to start update flow", null)
            }
        } catch (e: Exception) {
            pendingResult = null
            result.error("START_EXCEPTION", e.message, null)
        }
    }

    private fun completeUpdate(result: Result) {
        appUpdateManager.completeUpdate()
            .addOnSuccessListener {
                result.success(null)
            }
            .addOnFailureListener {
                result.error("COMPLETE_UPDATE_FAILED", it.message, null)
            }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    override fun onListen(arguments: Any?, events: EventSink?) {
        eventSink = events
        appUpdateManager.registerListener(installStateUpdatedListener)
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        appUpdateManager.unregisterListener(installStateUpdatedListener)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == REQUEST_CODE_UPDATE) {
            if (pendingResult != null) {
                if (resultCode == Activity.RESULT_OK) {
                    pendingResult?.success(null)
                } else if (resultCode == Activity.RESULT_CANCELED) {
                    pendingResult?.error("USER_CANCELED", "User canceled the update", null)
                } else {
                    pendingResult?.error("UPDATE_FAILED", "Update failed with result code $resultCode", null)
                }
                pendingResult = null
            }
            return true
        }
        return false
    }
}
