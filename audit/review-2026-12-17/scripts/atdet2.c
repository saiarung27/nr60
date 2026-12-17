/* Reviewer helper: read raw 8-bit images "W H\n<bytes>" from stdin, detect with the repo's NR60 family. */
#include <stdio.h>
#include <tag16h5.h>
#include "/home/claude/review/target/robotics/assets/nr60.h"
int main(int argc, char **argv) {
    int bits = argc > 1 ? atoi(argv[1]) : 2;
    apriltag_family_t *f = argc > 2 ? tag16h5_create() : nr60_create();
    apriltag_detector_t *td = apriltag_detector_create();
    td->quad_decimate = 1.0; td->nthreads = 1;
    apriltag_detector_add_family_bits(td, f, bits);
    int w, h;
    while (scanf("%d %d", &w, &h) == 2) {
        getchar();
        image_u8_t *img = image_u8_create(w, h);
        for (int y = 0; y < h; y++) if (fread(img->buf + y*img->stride, 1, w, stdin) != (size_t)w) return 2;
        zarray_t *hits = apriltag_detector_detect(td, img);
        printf("%d", zarray_size(hits));
        for (int i = 0; i < zarray_size(hits); i++) {
            apriltag_detection_t *d; zarray_get(hits, i, &d);
            printf(" %d %d %.2f %.2f", d->id, d->hamming, d->p[0][0], d->p[0][1]);
        }
        printf("\n"); fflush(stdout);
        apriltag_detections_destroy(hits); image_u8_destroy(img);
    }
    apriltag_detector_destroy(td); if (argc > 2) tag16h5_destroy(f); else nr60_destroy(f); return 0;
}
