/* Count AprilTag detections in raw 8-bit images read as "W H\n<bytes>". Usage: photos BITS nr60|16h5 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <tag16h5.h>
#include "../assets/nr60.h"

int main(int argc, char **argv) {
    if (argc != 3) return 2;
    apriltag_family_t *f = strcmp(argv[2], "16h5") ? nr60_create() : tag16h5_create();
    apriltag_detector_t *detector = apriltag_detector_create();
    if (!f || !detector) return 2;
    detector->quad_decimate = 1.0;
    apriltag_detector_add_family_bits(detector, f, atoi(argv[1]));
    int w, h;
    while (scanf("%d %d", &w, &h) == 2) {
        getchar();
        image_u8_t *img = image_u8_create(w, h);
        for (int y=0; y<h; y++) if (fread(img->buf + y*img->stride, 1, w, stdin) != (size_t)w) return 2;
        zarray_t *hits = apriltag_detector_detect(detector, img);
        printf("%d\n", zarray_size(hits));
        fflush(stdout);
        apriltag_detections_destroy(hits);
        image_u8_destroy(img);
    }
    return 0;
}
