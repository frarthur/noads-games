import 'dart:math';
import 'dart:typed_data';

class WaveGenerator {
  static Uint8List generate(double frequency, double durationMs, {double volume = 0.3, int sampleRate = 22050}) {
    final numSamples = (sampleRate * durationMs / 1000).round();
    final data = Int16List(numSamples);
    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final envelope = 1.0 - (i / numSamples);
      final sample = (sin(2 * pi * frequency * t) * volume * envelope * 32767).round();
      data[i] = sample.clamp(-32768, 32767);
    }
    final byteData = ByteData(44 + numSamples * 2);
    _writeWavHeader(byteData, numSamples, sampleRate);
    for (var i = 0; i < numSamples; i++) {
      byteData.setInt16(44 + i * 2, data[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  static Uint8List generateChirp(double freqStart, double freqEnd, double durationMs, {double volume = 0.3, int sampleRate = 22050}) {
    final numSamples = (sampleRate * durationMs / 1000).round();
    final data = Int16List(numSamples);
    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final progress = i / numSamples;
      final freq = freqStart + (freqEnd - freqStart) * progress;
      final phase = 2 * pi * (freqStart * t + 0.5 * (freqEnd - freqStart) * t * progress);
      final envelope = 1.0 - progress;
      final sample = (sin(phase) * volume * envelope * 32767).round();
      data[i] = sample.clamp(-32768, 32767);
    }
    final byteData = ByteData(44 + numSamples * 2);
    _writeWavHeader(byteData, numSamples, sampleRate);
    for (var i = 0; i < numSamples; i++) {
      byteData.setInt16(44 + i * 2, data[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  static Uint8List generateChord(List<double> freqs, double durationMs, {double volume = 0.2, int sampleRate = 22050}) {
    final numSamples = (sampleRate * durationMs / 1000).round();
    final data = Int16List(numSamples);
    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final envelope = 1.0 - (i / numSamples);
      var sample = 0.0;
      for (final f in freqs) {
        sample += sin(2 * pi * f * t);
      }
      data[i] = (sample * volume * envelope * 32767 / freqs.length).round().clamp(-32768, 32767);
    }
    final byteData = ByteData(44 + numSamples * 2);
    _writeWavHeader(byteData, numSamples, sampleRate);
    for (var i = 0; i < numSamples; i++) {
      byteData.setInt16(44 + i * 2, data[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  static void _writeWavHeader(ByteData data, int numSamples, int sampleRate) {
    final byteRate = sampleRate * 2;
    data.setUint8(0, 0x52); data.setUint8(1, 0x49); data.setUint8(2, 0x46); data.setUint8(3, 0x46);
    data.setInt32(4, 36 + numSamples * 2, Endian.little);
    data.setUint8(8, 0x57); data.setUint8(9, 0x41); data.setUint8(10, 0x56); data.setUint8(11, 0x45);
    data.setUint8(12, 0x66); data.setUint8(13, 0x6D); data.setUint8(14, 0x74); data.setUint8(15, 0x20);
    data.setInt32(16, 16, Endian.little);
    data.setInt16(20, 1, Endian.little);
    data.setInt16(22, 1, Endian.little);
    data.setInt32(24, sampleRate, Endian.little);
    data.setInt32(28, byteRate, Endian.little);
    data.setInt16(32, 2, Endian.little);
    data.setInt16(34, 16, Endian.little);
    data.setUint8(36, 0x64); data.setUint8(37, 0x61); data.setUint8(38, 0x74); data.setUint8(39, 0x61);
    data.setInt32(40, numSamples * 2, Endian.little);
  }
}
