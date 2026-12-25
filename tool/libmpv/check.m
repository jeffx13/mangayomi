// Plays clips through the library as the app does and checks what it draws: on
// the GPU, on the CPU while the app is away, and on the GPU again, and with a
// decoder that goes missing. Run in the iOS simulator by check.sh, which makes
// the clips: each frame has its number in black and white blocks along its top.
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <OpenGLES/EAGL.h>
#import <OpenGLES/ES3/gl.h>
#include <dlfcn.h>
#include <stdatomic.h>

#include "mpv/client.h"
#include "mpv/render_gl.h"

// Small: the simulator draws its OpenGL on the CPU.
enum { W = 320, H = 180 };

static mpv_handle *mpv;
static mpv_render_context *ctx;
static dispatch_semaphore_t updated;
static GLuint framebuffer;
static uint8_t cpu_pixels[W * H * 4], gpu_pixels[W * H * 4];
static int failures;

// The simulator can't give the GPU what the system's decoder decoded.
static BOOL only_cpu;

static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e9; }

static void check(BOOL ok, NSString *what) {
  printf("%s  %s\n", ok ? "ok  " : "FAIL", what.UTF8String);
  if (!ok) failures++;
}

static void must(int status, const char *what) {
  if (status >= 0) return;
  printf("FAIL  %s: %s\n", what, mpv_error_string(status));
  exit(2);
}

// Counted: no drawing or upload gets by without one of these.
static atomic_int gl_calls;
#define COUNTED(type, name, params, args) \
  static type counted_##name params { atomic_fetch_add(&gl_calls, 1); return name args; }
COUNTED(void, glBindTexture, (GLenum a, GLuint b), (a, b))
COUNTED(void, glBindBuffer, (GLenum a, GLuint b), (a, b))
COUNTED(void, glBindFramebuffer, (GLenum a, GLuint b), (a, b))
COUNTED(void, glUseProgram, (GLuint a), (a))
COUNTED(void, glDeleteTextures, (GLsizei a, const GLuint *b), (a, b))
COUNTED(GLenum, glGetError, (void), ())

static void *gl_function(void *_, const char *name) {
#define COUNT(n) if (!strcmp(name, #n)) return (void *)counted_##n;
  COUNT(glBindTexture) COUNT(glBindBuffer) COUNT(glBindFramebuffer)
  COUNT(glUseProgram) COUNT(glDeleteTextures) COUNT(glGetError)
  return dlsym(RTLD_DEFAULT, name);
}

static void on_update(void *_) { dispatch_semaphore_signal(updated); }

static void draw_on_cpu(void) {
  size_t stride = W * 4;
  mpv_render_param params[] = {{MPV_RENDER_PARAM_SW_SIZE, (int[]){W, H}},
                               {MPV_RENDER_PARAM_SW_FORMAT, "bgr0"},
                               {MPV_RENDER_PARAM_SW_STRIDE, &stride},
                               {MPV_RENDER_PARAM_SW_POINTER, cpu_pixels},
                               {0}};
  must(mpv_render_context_render(ctx, params), "drawing on the CPU");
}

static void draw_on_gpu(void) {
  mpv_opengl_fbo fbo = {framebuffer, W, H, 0};
  mpv_render_param params[] = {{MPV_RENDER_PARAM_OPENGL_FBO, &fbo}, {0}};
  must(mpv_render_context_render(ctx, params), "drawing on the GPU");
}

static void read_gpu(int y, int h, uint8_t *to) {
  glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
  glReadPixels(0, y, W, h, GL_RGBA, GL_UNSIGNED_BYTE, to);
}

static BOOL new_frame(void) {
  dispatch_semaphore_wait(updated, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_MSEC));
  return (mpv_render_context_update(ctx) & MPV_RENDER_UPDATE_FRAME) != 0;
}

static struct { double at; int number; } frames[100000];
static int count;

// Draws each new frame for a while and notes which one it was, and when.
static void play(double seconds, BOOL cpu) {
  for (double end = now() + seconds; now() < end;) {
    if (!new_frame()) continue;
    uint8_t row[W * 4];
    if (cpu || only_cpu) {
      draw_on_cpu();
      memcpy(row, cpu_pixels + H * 32 / 1080 * W * 4, sizeof(row));
    } else {
      draw_on_gpu();
      read_gpu(H * 32 / 1080, 1, row);
    }
    int number = 0;
    for (int i = 0; i < 16; i++)
      number |= (row[(2 * i + 1) * W / 32 * 4 + 1] > 128) << i;
    frames[count].at = now();
    frames[count++].number = number;
  }
}

// How far apart the CPU's and the GPU's pictures of this frame are, 0 to 255:
// a few, as they scale and fill in colors by different filters.
static double difference(void) {
  draw_on_cpu();
  if (only_cpu) return 0;
  draw_on_gpu();
  read_gpu(0, H, gpu_pixels);
  double sum = 0;
  for (int i = 0; i < W * H; i++)
    for (int c = 0; c < 3; c++)
      sum += abs(cpu_pixels[i * 4 + c] - gpu_pixels[i * 4 + 2 - c]);
  return sum / (W * H * 3);
}

static NSString *decoder(void) {
  // Empty after hardware gave way to software.
  char *current = mpv_get_property_string(mpv, "hwdec-current");
  return current && *current ? @(current) : @"no";
}

static BOOL decoded_by(NSString *name) { return [decoder() isEqual:name]; }

static void load(NSString *file) {
  const char *args[] = {"loadfile", file.fileSystemRepresentation, "replace", NULL};
  must(mpv_command(mpv, args), "loadfile");
  mpv_set_property_string(mpv, "pause", "no");
}

static atomic_bool listening;

// How long the sound stood still at worst while [block] ran.
static double silence(void (^block)(void)) {
  __block double worst = 0;
  dispatch_semaphore_t ended = dispatch_semaphore_create(0);
  atomic_store(&listening, true);
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
    double last = -1, moved = now();
    while (atomic_load(&listening)) {
      double at = -1;
      mpv_get_property(mpv, "audio-pts", MPV_FORMAT_DOUBLE, &at);
      if (at != last && at >= 0) {
        last = at;
        moved = now();
      }
      worst = MAX(worst, now() - moved);
      usleep(3000);
    }
    dispatch_semaphore_signal(ended);
  });
  block();
  atomic_store(&listening, false);
  dispatch_semaphore_wait(ended, DISPATCH_TIME_FOREVER);
  return worst;
}

typedef struct { double picture, sound; int lost, back, gl; } Trip;

// Plays on through leaving the app for a while and coming back.
static Trip trip(const char *what, void (^leave)(void), double away) {
  play(2, NO);
  __block int first = count, calls = 0;
  Trip t = {0};
  t.sound = silence(^{
    if (leave) leave();
    calls = atomic_load(&gl_calls);
    play(away, YES);
    calls = atomic_load(&gl_calls) - calls;
    play(3, NO);
  });
  t.gl = calls;
  for (int i = first; i < count; i++) {
    t.picture = MAX(t.picture, frames[i].at - frames[i - 1].at);
    int step = frames[i].number - frames[i - 1].number;
    if (step > 0) t.lost += step - 1;
    if (step < 0) t.back++;
  }
  printf("      %s: the picture stood for %.0f ms, the sound for %.0f ms; %d frames lost, %d steps back; decoder %s\n",
         what, t.picture * 1000, t.sound * 1000, t.lost, t.back, decoder().UTF8String);
  return t;
}

// iOS takes the decoder away, and gives another at once, or after a while.
static void lose_the_decoder(NSString *file) {
  void (*lose_decoder)(int) = dlsym(RTLD_DEFAULT, "lose_decoder");
  load(file);
  play(1, NO);
  check(decoded_by(@"videotoolbox"), @"the system decodes");

  Trip t = trip("decoder lost", ^{ lose_decoder(0); }, 3);
  check(t.lost <= 8 && !t.back && t.picture < 0.4, @"another decoder goes on where the lost one stopped");
  check(t.sound < 0.1, @"the sound goes on through it");
  check(decoded_by(@"videotoolbox"), @"and it is the system's");

  t = trip("no decoder", ^{ lose_decoder(1); }, 3);
  check(t.lost <= 8 && !t.back && t.picture < 0.4 && decoded_by(@"no"), @"software goes on while there is no other");

  t = trip("decoder back", ^{ lose_decoder(0); }, 10);
  check(t.lost <= 2 && !t.back && decoded_by(@"videotoolbox"), @"until there is one again");
}

// The audio session is the app's: a player that opens its sound and closes
// leaves it as it was.
static void leave_the_session(NSString *file) {
  AVAudioSession *session = AVAudioSession.sharedInstance;
  [session setCategory:AVAudioSessionCategoryAmbient error:nil];
  NSString *before = [session.category stringByAppendingString:session.mode];
  mpv_handle *player = mpv_create();
  must(mpv_set_option_string(player, "ao", "audiounit,null"), "ao");
  must(mpv_set_option_string(player, "vid", "no"), "vid");
  must(mpv_initialize(player), "mpv");
  const char *args[] = {"loadfile", file.fileSystemRepresentation, NULL};
  must(mpv_command(player, args), "loadfile");
  for (double end = now() + 10; now() < end;)
    if (mpv_wait_event(player, 1)->event_id == MPV_EVENT_PLAYBACK_RESTART) break;
  char *ao = mpv_get_property_string(player, "current-ao");
  NSString *playing = [session.category stringByAppendingString:session.mode];
  mpv_terminate_destroy(player);
  NSString *after = [session.category stringByAppendingString:session.mode];
  check([playing isEqual:before] && [after isEqual:before],
        [NSString stringWithFormat:@"the audio session stays the app's (%s: %@, %@, %@)", ao, before, playing, after]);
  mpv_free(ao);
}

int main(int argc, char **argv) {
  @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    NSString *a = [@(argv[1]) stringByAppendingPathComponent:@"a.mp4"];
    NSString *b = [@(argv[1]) stringByAppendingPathComponent:@"b.mkv"];
    updated = dispatch_semaphore_create(0);

    EAGLContext *gl = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES3];
    [EAGLContext setCurrentContext:gl];
    GLuint texture;
    glGenTextures(1, &texture);
    glBindTexture(GL_TEXTURE_2D, texture);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, W, H, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glGenFramebuffers(1, &framebuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, texture, 0);

    mpv = mpv_create();
    const char *options[][2] = {{"vo", "libmpv"}, {"ao", "null"}, {"idle", "yes"},
                                {"keep-open", "yes"}, {"hwdec", argv[2]}, {"osd-level", "0"},
                                {"gpu-dumb-mode", "yes"}, {"terminal", "yes"}, {"msg-level", "all=warn,vd=v"}};
    for (int i = 0; i < sizeof(options) / sizeof(*options); i++)
      must(mpv_set_option_string(mpv, options[i][0], options[i][1]), options[i][0]);
    must(mpv_initialize(mpv), "mpv");
    mpv_opengl_init_params init = {gl_function, NULL};
    mpv_render_param params[] = {{MPV_RENDER_PARAM_API_TYPE, MPV_RENDER_API_TYPE_OPENGL},
                                 {MPV_RENDER_PARAM_OPENGL_INIT_PARAMS, &init},
                                 {0}};
    must(mpv_render_context_create(&ctx, mpv, params), "opening the renderer");
    mpv_render_context_set_update_callback(ctx, on_update, NULL);

    only_cpu = strcmp(argv[2], "no") != 0;
    if (only_cpu) lose_the_decoder(a);

    // A busy machine stutters now and then; a fault does each time.
    load(a);
    BOOL drawn = NO, heard = NO;
    int gl_away = 0;
    for (int i = 0; i < 3 && !(drawn && heard); i++) {
      Trip t = trip("leaving", nil, 3);
      drawn |= t.lost <= 1 && !t.back && t.picture < 0.12;
      heard |= t.sound < 0.1;
      gl_away += t.gl;
    }
    check(drawn, @"each frame is drawn through leaving and coming back");
    check(heard, @"the sound goes on through it");
    check(gl_away == 0, [NSString stringWithFormat:@"no OpenGL while away (%d calls)", gl_away]);

    mpv_set_property_string(mpv, "pause", "yes");
    play(0.3, NO);
    double d = difference();
    check(d < 6, [NSString stringWithFormat:@"the CPU draws the GPU's picture (%.1f apart)", d]);
    int opaque = 0;
    for (int i = 0; i < W * H; i++)
      opaque += cpu_pixels[i * 4 + 3] == 255;
    check(opaque == W * H, [NSString stringWithFormat:@"and leaves nothing to see through (%d of %d)", opaque, W * H]);

    // The next file, of another size and format, starts while the app is away.
    play(0.2, YES);
    int calls = atomic_load(&gl_calls), first = count;
    load(b);
    play(3, YES);
    check(atomic_load(&gl_calls) == calls, @"no OpenGL for another file while away");
    check(count - first > 20 && frames[count - 1].number > 40,
          [NSString stringWithFormat:@"another file plays while away (frame %d, %d drawn)", frames[count - 1].number, count - first]);
    first = count;
    play(3, NO);
    check(count - first > 2 && frames[count - 1].number > frames[first].number,
          [NSString stringWithFormat:@"and in the app again (frame %d, %d drawn)", frames[count - 1].number, count - first]);
    mpv_set_property_string(mpv, "pause", "yes");
    play(0.3, NO);
    d = difference();
    check(d < 6, [NSString stringWithFormat:@"with the same picture (%.1f apart)", d]);

    // Closed while away, when nothing may be drawn or freed with OpenGL.
    [EAGLContext setCurrentContext:nil];
    mpv_render_context_free(ctx);
    mpv_terminate_destroy(mpv);
    check(true, @"closes while away");

    leave_the_session(a);
  }
  printf("%s\n", failures ? "FAILED" : "all ok");
  return failures ? 1 : 0;
}
