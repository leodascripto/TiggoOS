package org.tiggoos.auto.assistant

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import java.util.Locale

/**
 * One-shot speech recognition with the phone's recognizer (offline when the language pack is installed).
 * v1 uses the phone microphone; the car microphone (CarAudioRecord) needs car API level 5+ and is a later step.
 */
class Listener(private val ctx: Context, private val onText: (String) -> Unit, private val onEnd: (error: Boolean) -> Unit) {
    private var sr: SpeechRecognizer? = null

    val available get() = SpeechRecognizer.isRecognitionAvailable(ctx)

    fun start() {
        stop()
        val r = SpeechRecognizer.createSpeechRecognizer(ctx)
        sr = r
        r.setRecognitionListener(object : RecognitionListener {
            override fun onResults(results: Bundle?) {
                val text = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()
                if (!text.isNullOrBlank()) onText(text)
                onEnd(text.isNullOrBlank())
                stop()
            }
            override fun onError(error: Int) { onEnd(true); stop() }
            override fun onReadyForSpeech(params: Bundle?) {}
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {}
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {}
            override fun onPartialResults(partialResults: Bundle?) {}
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })
        r.startListening(Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault().toLanguageTag())
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1))
    }

    fun stop() {
        sr?.destroy()
        sr = null
    }
}
