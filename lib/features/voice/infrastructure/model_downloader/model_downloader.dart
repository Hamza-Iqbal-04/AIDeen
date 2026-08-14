import 'dart:io';

enum DownloadPhase { downloading, verifying, extracting, validatingFiles, done, error }
class DownloadProgress {
  final String modelId;
  final int bytesDownloaded;
  final int totalBytes; // 0 if Content-Length unknown
  final DownloadPhase phase;
  final String? errorMessage;

  const DownloadProgress({
    required this.modelId,
    required this.bytesDownloaded,
    required this.totalBytes,
    required this.phase,
    this.errorMessage,
  });
}

class ModelDownloader {
  Stream<DownloadProgress> download({
    required String modelId,
    required String url,
    required String destPath,
    required String expectedSha256,
    required int expectedSizeBytes,
  }) async* {
    final client = HttpClient();
    final file = File('$destPath.tmp');
    int existingLength = 0;
    
    if (file.existsSync()) {
      existingLength = file.lengthSync();
      // If the file is already fully downloaded or larger than expected, start over
      if (existingLength >= expectedSizeBytes && expectedSizeBytes > 0) {
        file.deleteSync();
        existingLength = 0;
      }
    }
    
    try {
      final request = await client.getUrl(Uri.parse(url));
      
      // Add standard User-Agent to prevent 403 Forbidden from HuggingFace / Cloudflare
      request.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36');
      
      if (existingLength > 0) {
        request.headers.add(HttpHeaders.rangeHeader, 'bytes=$existingLength-');
      }
      
      final response = await request.close();
      
      if (response.statusCode != 200 && response.statusCode != 206) {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
      
      final bool isResuming = response.statusCode == 206;
      int bytesDownloaded = isResuming ? existingLength : 0;
      
      final totalBytes = response.contentLength > 0 
          ? (isResuming ? existingLength + response.contentLength : response.contentLength) 
          : expectedSizeBytes;
          
      final sink = file.openWrite(mode: isResuming ? FileMode.append : FileMode.write);
      
      await for (final chunk in response) {
        bytesDownloaded += chunk.length;
        sink.add(chunk);
        
        yield DownloadProgress(
          modelId: modelId,
          bytesDownloaded: bytesDownloaded,
          totalBytes: totalBytes,
          phase: DownloadPhase.downloading,
        );
      }
      
      await sink.flush();
      await sink.close();
      
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: bytesDownloaded,
        totalBytes: totalBytes,
        phase: DownloadPhase.verifying,
      );
      
      // Verification will happen outside by caller
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: bytesDownloaded,
        totalBytes: totalBytes,
        phase: DownloadPhase.done,
      );
      
    } catch (e) {
      // Do not delete the file here so we can resume later!
      yield DownloadProgress(
        modelId: modelId,
        bytesDownloaded: existingLength,
        totalBytes: expectedSizeBytes,
        phase: DownloadPhase.error,
        errorMessage: e.toString(),
      );
    } finally {
      client.close();
    }
  }
}
