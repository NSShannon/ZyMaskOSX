//
//
// Constants.h
// ZyMaskOSX
//
// Created by Shannon
        

#ifndef Constants_h
#define Constants_h

#include "../ZyMask/ZyMaskBridge.h"

typedef NS_ENUM(NSUInteger, ExportFormatOptions)
{
    ExportFormatOptionsHexUnspaced,
    ExportFormatOptionsHexSpaced,
    ExportFormatOptionsCArrayHex,
    ExportFormatOptionsCArrayDecimal,
    ExportFormatOptionsPythonBytes,
    ExportFormatOptionsHexCollapsedWildcards,
    ExportFormatOptionsIDAPattern,
    ExportFormatOptionsByteArrayWithMask
};

#endif /* Constants_h */
