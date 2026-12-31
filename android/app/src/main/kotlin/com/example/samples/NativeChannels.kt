package com.example.samples

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.BatteryManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import io.flutter.plugin.common.StringCodec
import java.util.concurrent.Executors

/** Нативная часть демо platform channels (цель 5 ИПР). */
class NativeChannels(
    private val context: Context,
    messenger: BinaryMessenger,
) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private val accelerometer = AccelerometerStreamHandler(context)

    private val deviceChannel = MethodChannel(messenger, "samples/device")

    // Обработчик этого канала работает в фоновой очереди, а не на главном потоке.
    private val heavyChannel = MethodChannel(
        messenger,
        "samples/heavy",
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )
    private val accelerometerChannel = EventChannel(messenger, "samples/accelerometer")
    private val chatChannel = BasicMessageChannel(messenger, "samples/chat", StringCodec.INSTANCE)

    fun register() {
        deviceChannel.setMethodCallHandler(this::onDeviceCall)
        heavyChannel.setMethodCallHandler(this::onHeavyCall)
        accelerometerChannel.setStreamHandler(accelerometer)
        chatChannel.setMessageHandler { message, reply ->
            reply.reply("Kotlin получил «$message»")
            // Через секунду Kotlin начинает разговор сам и ждёт ответ Dart.
            mainHandler.postDelayed(this::askDart, 1000)
        }
    }

    fun dispose() {
        mainHandler.removeCallbacksAndMessages(null)
        executor.shutdownNow()
        accelerometer.stop()
        deviceChannel.setMethodCallHandler(null)
        heavyChannel.setMethodCallHandler(null)
        accelerometerChannel.setStreamHandler(null)
        chatChannel.setMessageHandler(null)
    }

    private fun onDeviceCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "batteryLevel" -> {
                val manager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
                val level = manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                if (level in 0..100) {
                    result.success(level)
                } else {
                    result.error("UNAVAILABLE", "Уровень заряда недоступен", null)
                }
            }
            "deviceInfo" -> result.success(
                mapOf(
                    "model" to Build.MODEL,
                    "manufacturer" to Build.MANUFACTURER,
                    "sdk" to Build.VERSION.SDK_INT,
                ),
            )
            // Показывает, во что кодек превратил каждое значение из Dart.
            "describeTypes" -> {
                val values = call.arguments as? Map<*, *>
                result.success(
                    values?.entries?.associate { (name, value) ->
                        name.toString() to (value?.javaClass?.simpleName ?: "null")
                    },
                )
            }
            // Намеренная ошибка: расчёт на главном потоке.
            "countPrimesOnMain" -> respondWithPrimes(call, result)
            // Правильно: свой поток для расчёта, ответ с главного.
            "countPrimesOnExecutor" -> executor.execute {
                val response = primesResponse(call)
                mainHandler.post { sendPrimes(response, result) }
            }
            "fail" -> result.error("DEMO_ERROR", "Ошибка из Kotlin", null)
            else -> result.notImplemented()
        }
    }

    private fun onHeavyCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "countPrimes" -> respondWithPrimes(call, result)
            else -> result.notImplemented()
        }
    }

    private fun respondWithPrimes(call: MethodCall, result: MethodChannel.Result) =
        sendPrimes(primesResponse(call), result)

    /** null, если аргумент неверный. */
    private fun primesResponse(call: MethodCall): Map<String, Any>? {
        val limit = call.argument<Int>("limit") ?: return null
        if (limit < 0) return null
        return mapOf(
            "count" to countPrimes(limit),
            "thread" to Thread.currentThread().name,
        )
    }

    private fun sendPrimes(response: Map<String, Any>?, result: MethodChannel.Result) {
        if (response == null) {
            result.error("BAD_ARGUMENT", "limit должен быть не меньше нуля", null)
        } else {
            result.success(response)
        }
    }

    private fun askDart() {
        chatChannel.send("Как дела?") { reply ->
            Toast.makeText(context, reply ?: "Dart не ответил", Toast.LENGTH_SHORT).show()
        }
    }

    private fun countPrimes(limit: Int): Int =
        (2..limit).count { number ->
            var divisor = 2
            while (divisor.toLong() * divisor <= number && number % divisor != 0) divisor++
            divisor.toLong() * divisor > number
        }
}

/** Датчик включён, только пока на стрим подписан Dart. */
private class AccelerometerStreamHandler(context: Context) :
    EventChannel.StreamHandler,
    SensorEventListener {

    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var events: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        val sensorMissing = (arguments as? Map<*, *>)?.get("sensorMissing") == true
        val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (sensorMissing || sensor == null) {
            sink.error("NO_SENSOR", "Акселерометр не найден", null)
            return
        }
        events = sink
        // Без Handler события приходят на главный поток, как и требует EventSink.
        sensorManager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) = stop()

    fun stop() {
        sensorManager.unregisterListener(this)
        events = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        val values = DoubleArray(3) { event.values[it].toDouble() }
        events?.success(values)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
