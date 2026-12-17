#include <stdio.h>
#include "../assets/nr60.h"

static unsigned turn(unsigned w) {
    unsigned y = 0;
    for (int i=0; i<16; i++) y |= ((w >> i) & 1U) << (4*(i%4)+3-i/4);
    return y;
}

static int observe(apriltag_detector_t *detector, image_u8_t *img, unsigned w, int id, int errors) {
    memset(img->buf, 255, img->stride * img->height);
    for (int y=0; y<6; y++) for (int x=0; x<6; x++) {
        const int black = !x || !y || x==5 || y==5 || ((w >> (4*(y-1)+x-1)) & 1U);
        if (black) for (int j=0; j<12; j++)
            memset(img->buf + (24+12*y+j)*img->stride + 24+12*x, 0, 12);
    }
    zarray_t *hits = apriltag_detector_detect(detector, img);
    int ok = zarray_size(hits)==1;
    if (ok) {
        apriltag_detection_t *tag;
        zarray_get(hits,0,&tag);
        ok = tag->id==id && tag->hamming==errors;
    }
    apriltag_detections_destroy(hits);
    if (!ok) fprintf(stderr,"failed id=%d word=%04x errors=%d\n", id, w, errors);
    return ok;
}

int main(void) {
    apriltag_family_t *f = nr60_create();
    apriltag_detector_t *detector = apriltag_detector_create();
    image_u8_t *img = image_u8_create(120,120);
    if (!f || !detector || !img) return 2;
    detector->quad_decimate = 1.0;
    apriltag_detector_add_family_bits(detector, f, 2);
    int count = 0;
    for (int id=0; id<60; id++) {
        unsigned w;
        if (scanf("%x", &w)!=1 || w>65535) return 2;
        image_u8_t *ref = apriltag_to_image(f, id);
        if (!ref || ref->width!=8 || ref->height!=8) return 3;
        for (int i=0; i<16; i++) {
            int white = ref->buf[(2+i/4)*ref->stride + 2+i%4] != 0;
            if (white == (int)((w >> i)&1U)) return 4;
        }
        image_u8_destroy(ref);
        for (int k=0; k<4; k++, w=turn(w)) {
            if (!observe(detector, img, w, id, 0)) return 5;
            count++;
            for (int a=0; a<16; a++) {
                if (!observe(detector, img, w ^ (1U<<a), id, 1)) return 6;
                count++;
                for (int b=0; b<a; b++) {
                    if (!observe(detector,img,w ^ (1U<<a) ^ (1U<<b),id,2)) return 7;
                    count++;
                }
            }
        }
    }
    image_u8_destroy(img);
    apriltag_detector_destroy(detector);
    nr60_destroy(f);
    printf("AprilTag 3 passed %d rendered ID and error-count checks.\n",count);
    return count==32880 ? 0 : 1;
}
