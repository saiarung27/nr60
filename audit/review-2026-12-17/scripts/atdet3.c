/* Reviewer helper: read raw 8-bit images "W H\n<bytes>" from stdin; family argv[2] in {nr60,16h5,36h11}; print n then (id hamming cx cy) per hit. */
#include <stdio.h>
#include <string.h>
#include <tag16h5.h>
#include <tag36h11.h>
#include "/home/claude/review/target/robotics/assets/nr60.h"
int main(int argc, char **argv) {
    int bits = argc > 1 ? atoi(argv[1]) : 2;
    const char *fam = argc > 2 ? argv[2] : "nr60";
    apriltag_family_t *f = !strcmp(fam, "16h5") ? tag16h5_create() : !strcmp(fam, "36h11") ? tag36h11_create() : nr60_create();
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
            printf(" %d %d %.1f %.1f", d->id, d->hamming, d->c[0], d->c[1]);
        }
        printf("\n"); fflush(stdout);
        apriltag_detections_destroy(hits); image_u8_destroy(img);
    }
    return 0;
}
