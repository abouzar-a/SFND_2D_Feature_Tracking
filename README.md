# SFND 2D Feature Tracking

<img src="images/keypoints.png" width="820" height="248" />

The idea of the camera course is to build a collision detection system - that's the overall goal for the Final Project. As a preparation for this, you will now build the feature tracking part and test various detector / descriptor combinations to see which ones perform best. This mid-term project consists of four parts:

* First, you will focus on loading images, setting up data structures and putting everything into a ring buffer to optimize memory load. 
* Then, you will integrate several keypoint detectors such as HARRIS, FAST, BRISK and SIFT and compare them with regard to number of keypoints and speed. 
* In the next part, you will then focus on descriptor extraction and matching using brute force and also the FLANN approach we discussed in the previous lesson. 
* In the last part, once the code framework is complete, you will test the various algorithms in different combinations and compare them with regard to some performance measures. 

See the classroom instruction and code comments for more details on each of these parts. Once you are finished with this project, the keypoint matching part will be set up and you can proceed to the next lesson, where the focus is on integrating Lidar points and on object detection using deep-learning. 

## Dependencies for Running Locally
1. cmake >= 2.8
 * All OSes: [click here for installation instructions](https://cmake.org/install/)

2. make >= 4.1 (Linux, Mac), 3.81 (Windows)
 * Linux: make is installed by default on most Linux distros
 * Mac: [install Xcode command line tools to get make](https://developer.apple.com/xcode/features/)
 * Windows: [Click here for installation instructions](http://gnuwin32.sourceforge.net/packages/make.htm)

3. OpenCV >= 4.1
 * All OSes: refer to the [official instructions](https://docs.opencv.org/master/df/d65/tutorial_table_of_content_introduction.html)
 * This must be compiled from source using the `-D OPENCV_ENABLE_NONFREE=ON` cmake flag for testing the SIFT and SURF detectors. If using [homebrew](https://brew.sh/): `$> brew install --build-from-source opencv` will install required dependencies and compile opencv with the `opencv_contrib` module by default (no need to set `-DOPENCV_ENABLE_NONFREE=ON` manually). 
 * The OpenCV 4.1.0 source code can be found [here](https://github.com/opencv/opencv/tree/4.1.0)

4. gcc/g++ >= 5.4
  * Linux: gcc / g++ is installed by default on most Linux distros
  * Mac: same deal as make - [install Xcode command line tools](https://developer.apple.com/xcode/features/)
  * Windows: recommend using either [MinGW-w64](http://mingw-w64.org/doku.php/start) or [Microsoft's VCPKG, a C++ package manager](https://docs.microsoft.com/en-us/cpp/build/install-vcpkg?view=msvc-160&tabs=windows). VCPKG maintains its own binary distributions of OpenCV and many other packages. To see what packages are available, type `vcpkg search` at the command prompt. For example, once you've _VCPKG_ installed, you can install _OpenCV 4.1_ with the command:
```bash
c:\vcpkg> vcpkg install opencv4[nonfree,contrib]:x64-windows
```
Then, add *C:\vcpkg\installed\x64-windows\bin* and *C:\vcpkg\installed\x64-windows\debug\bin* to your user's _PATH_ variable. Also, set the _CMake Toolchain File_ to *c:\vcpkg\scripts\buildsystems\vcpkg.cmake*.


## Basic Build Instructions

1. Clone this repo.
2. Make a build directory in the top level directory: `mkdir build && cd build`
3. Compile: `cmake .. && make`
4. Run it: `./2D_feature_tracking`.



## Performance Evaluation (MP.7–MP.9)

All measurements were taken over the 10 provided KITTI frames. Keypoints were
restricted to the preceding vehicle (MP.3), matching was done with KNN and a
Lowe ratio of 0.8 (MP.6) using the brute-force matcher. The BRIEF and FREAK
descriptors require the opencv_contrib module (xfeatures2d), which is not part
of the OpenCV build used here, so they could not be evaluated; their code is
included but commented out.

### MP.7 — Number of keypoints on the preceding vehicle

Average number of keypoints inside the vehicle rectangle per frame:

| Detector | Keypoints on vehicle |
|---|---|
| SHITOMASI | 118 |
| HARRIS | 51–63 (unstable, up to 322 on single frames) |
| FAST | 149 |
| BRISK | 271 |
| ORB | 113 |
| AKAZE | 165 |
| SIFT | 136 |

BRISK detects by far the most keypoints on the vehicle, followed by AKAZE and
FAST. Harris finds the fewest and is very unstable from frame to frame.

### MP.8 — Number of matched keypoints

Average number of matches over the 9 frame pairs:

| Detector + Descriptor | Matches |
|---|---|
| SHITOMASI + SIFT | 103 |
| HARRIS + ORB | 26 |
| HARRIS + SIFT | 35 (unstable) |
| FAST + BRISK | 105 |
| FAST + ORB | 122 |
| FAST + SIFT | 116 |
| BRISK + BRISK | 178 |
| BRISK + SIFT | 182 |
| ORB + SIFT | 84 |
| AKAZE + BRISK | 134 |
| AKAZE + ORB | 128 |
| AKAZE + AKAZE | 133 |
| AKAZE + SIFT | 141 |
| SIFT + SIFT | 88 |

BRISK detector combinations yield the most matches (about 175–180), mainly
because BRISK also detects the most keypoints. FAST + ORB reaches 122 matches
from only about 149 vehicle keypoints, which is a very high match ratio. The
combination SIFT detector + ORB descriptor crashes with an out-of-memory error
in OpenCV, because the large SIFT keypoint sizes are incompatible with the ORB
descriptor, so this combination is not usable.

### MP.9 — Timing and recommendation

Typical detection + description time per frame:

| Detector + Descriptor | Detection | Description | Total |
|---|---|---|---|
| FAST + ORB | 0.8 ms | 1.0 ms | 1.8 ms |
| FAST + BRISK | 0.9 ms | 3 ms | 4 ms |
| SHITOMASI + ORB | 13 ms | 1 ms | 14 ms |
| ORB + ORB | 10 ms | 6 ms | 16 ms |
| BRISK + BRISK | 78 ms | 6 ms | 84 ms |
| AKAZE + BRISK | 90 ms | 4.5 ms | 95 ms |
| SIFT + SIFT | 120 ms | 95 ms | 215 ms |

For a self-driving car, **FAST + ORB** is the recommended combination. It is
by far the fastest (about 1.8 ms per frame, easily real-time even on embedded
hardware) while still delivering about 122 stable matches on the preceding
vehicle, close to the best absolute numbers. BRISK combinations provide more
matches (about 178) but cost about 84 ms per frame, which is too slow for a
10–20 Hz perception pipeline once the rest of the stack is added. SIFT-based
combinations are the slowest and do not compensate with more matches.
