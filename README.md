
# ZyMaskOSX

macOS tool for generating masked byte patterns from x86-64 opcodes.

I often found myself manually inserting wildcards in x86 instructions so I decided to write this tool to help me with that.


## How to use it

Just paste your raw hex bytes and select which instruction components to wildcard.


## Features


- Mask individual instruction components: SIB, ModRM, Immediates, Displacement, REX, VEX, EVEX and Legacy Prefixes (segment, lock/rep, operand size, address size)
- Export as hex (spaced or unspaced), C array (hex or decimal), or Python bytes literal   
- Powered by https://github.com/zyantific/zydis


## Building

i'm using **CMake** to build the Zydis and core libraries and **Xcode** to compile the project.

1. Build the libraries

```c
  git clone https://github.com/<owner>/ZyMaskOSX.git
  cd ZyMaskOSX
  git submodule update --init --recursive
  cmake -S . -B build-cmake -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64"
  cmake --build build-cmake
```

2. Open and build the Xcode project

```c
open ZyMaskOSX.xcodeproj
```

## Download

ZyMask can be downloaded from the [releases](https://github.com/NSShannon/ZyMaskOSX/releases) page


## Screenshots

<img src="images/0.png" alt="Screenshot" width="200"/>

![](images/1.png)
![](images/2.png)
![](images/3.png)

## Thanks to 

- [zydis](https://zydis.re)
- Daax for the [intel manual](https://revers.engineering/x86/)
