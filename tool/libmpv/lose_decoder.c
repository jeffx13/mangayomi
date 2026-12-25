// Comes between FFmpeg and the system's video decoder in check.sh, to take the
// decoder away as iOS does when the phone is locked or an app leaves the screen.
#include <VideoToolbox/VideoToolbox.h>
#include <stdatomic.h>

static _Atomic(VTDecompressionSessionRef) session, lost;
static atomic_int none_left;

// With [for_good], no other is to be had until the next call.
void lose_decoder(int for_good) {
  none_left = for_good;
  lost = session;
}

static OSStatus create(CFAllocatorRef allocator, CMVideoFormatDescriptionRef format,
                       CFDictionaryRef wanted, CFDictionaryRef buffers,
                       const VTDecompressionOutputCallbackRecord *callback,
                       VTDecompressionSessionRef *res) {
  if (none_left) return kVTVideoDecoderNotAvailableNowErr;
  // [wanted] asks for hardware, which a virtual machine lacks.
  OSStatus status = VTDecompressionSessionCreate(allocator, format, NULL, buffers, callback, res);
  if (!status) {
    session = *res;
    lost = NULL;
  }
  return status;
}

static OSStatus decode(VTDecompressionSessionRef with, CMSampleBufferRef sample,
                       VTDecodeFrameFlags flags, void *frame, VTDecodeInfoFlags *info) {
  if (with == lost) return kVTInvalidSessionErr;
  return VTDecompressionSessionDecodeFrame(with, sample, flags, frame, info);
}

__attribute__((used, section("__DATA,__interpose")))
static const struct { const void *with, *what; } interpose[] = {
  {create, VTDecompressionSessionCreate},
  {decode, VTDecompressionSessionDecodeFrame}};
