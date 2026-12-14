//
//
// ZyMaskBridge.hpp
// ZyMaskOSX
//
// Created by Shannon


#include "ZyMaskBridge.h"
#include "ZyMask.hpp"
#include "MachO.hpp"
#include "PatternScan.hpp"


NSErrorDomain const ZyMaskErrorDomain = @"ZyMaskErrorDomain";

@implementation ZyInstructionInfo
@end

@implementation ZyScanResult
@end

static NSError *ZyMaskError(ZyMaskErrorCode code, const std::string& message)
{
    return [NSError errorWithDomain:ZyMaskErrorDomain
                               code:code
                           userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithUTF8String:message.c_str()]}];
}

@implementation ZyBinaryImage
{
    NSData *_data;
    std::vector<zymask::macho::Slice> _slices;
}

+(instancetype)imageWithURL:(NSURL *)url error:(NSError **)error
{
    NSData *data = [NSData dataWithContentsOfURL:url options:NSDataReadingMappedIfSafe error:error];
    if (!data)
        return nil;

    std::span<const uint8_t> bytes(static_cast<const uint8_t *>(data.bytes), data.length);
    auto slices = zymask::macho::GetSlices(bytes);
    if (!slices)
    {
        if (error)
            *error = ZyMaskError(ZyMaskErrorCodeInvalidBinary, slices.error());
        return nil;
    }

    ZyBinaryImage *image = [ZyBinaryImage new];
    image->_url = [url copy];
    image->_data = data;
    image->_slices = std::move(*slices);

    NSMutableArray<NSString *> *architectures = [NSMutableArray arrayWithCapacity:image->_slices.size()];
    for (const auto& slice : image->_slices)
        [architectures addObject:[NSString stringWithUTF8String:slice.arch.c_str()]];
    image->_architectures = architectures;

    return image;
}

-(ZyScanResult *)scanPattern:(NSArray<NSString *> *)tokens
           architectureIndex:(NSUInteger)architectureIndex
                    codeOnly:(BOOL)codeOnly
                  maxMatches:(NSUInteger)maxMatches
                       error:(NSError **)error
{
    if (architectureIndex >= _slices.size())
    {
        if (error)
            *error = ZyMaskError(ZyMaskErrorCodeInvalidBinary, "Invalid architecture");
        return nil;
    }

    std::vector<zymask::PatternByte> pattern;
    pattern.reserve(tokens.count);
    for (NSString *token in tokens)
    {
        if ([token isEqualToString:@"??"])
        {
            pattern.push_back(std::nullopt);
            continue;
        }

        unsigned int value = 0;
        NSScanner *scanner = [NSScanner scannerWithString:token];
        if (token.length != 2 || ![scanner scanHexInt:&value] || !scanner.isAtEnd)
        {
            if (error)
                *error = ZyMaskError(ZyMaskErrorCodeInvalidPattern, "Invalid pattern byte " + std::string(token.UTF8String));
            return nil;
        }
        pattern.push_back(static_cast<uint8_t>(value));
    }

    const auto& slice = _slices[architectureIndex];
    std::span<const uint8_t> bytes = std::span<const uint8_t>(static_cast<const uint8_t *>(_data.bytes), _data.length).subspan(slice.offset, slice.size);

    auto scan = zymask::ScanSlice(bytes, pattern, codeOnly, maxMatches);
    if (!scan)
    {
        if (error)
            *error = ZyMaskError(ZyMaskErrorCodeInvalidPattern, scan.error());
        return nil;
    }

    NSMutableArray<NSNumber *> *addresses = [NSMutableArray arrayWithCapacity:scan->addresses.size()];
    for (const uint64_t address : scan->addresses)
        [addresses addObject:@(address)];

    ZyScanResult *result = [ZyScanResult new];
    result.addresses = addresses;
    result.truncated = scan->truncated;
    return result;
}

@end



static BOOL ParseHexStringToBytes(NSString *input, std::vector<ZyanU8>& outBytes, NSError **error)
{
    outBytes.clear();
    
    NSArray<NSString *> *tokens = input ? [input componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] : @[];
    
    for(NSString *token in tokens)
    {
        if(token.length == 0)
            continue;
        
        // allow both "9090" and "90 90"
        if(token.length % 2 != 0)
        {
            if(error)
            {
                *error = [NSError errorWithDomain:ZyMaskErrorDomain
                        code:ZyMaskErrorCodeOddLengthToken
                        userInfo:@{NSLocalizedDescriptionKey:@"Invalid opcode"}];
            }
            
            return NO;
        }
        
        for(NSUInteger i = 0; i < token.length; i += 2)
        {
            NSString *pair = [token substringWithRange:NSMakeRange(i, 2)];
            unsigned int value = 0;
            NSScanner *scanner = [NSScanner scannerWithString:pair];
            
            if(![scanner scanHexInt:&value] || ![scanner isAtEnd])
            {
                if(error)
                {
                    *error = [NSError errorWithDomain:ZyMaskErrorDomain
                            code:ZyMaskErrorCodeInvalidHexByte
                            userInfo:@{
                        NSLocalizedDescriptionKey:
                            [NSString stringWithFormat:@"Failed to parse hex byte %@", pair]
                    }];
                }
                
                return NO;
            }
            
            outBytes.push_back(static_cast<ZyanU8>(value));
        }
    }
    
    if(outBytes.empty())
    {
        if(error)
        {
            *error = [NSError errorWithDomain:ZyMaskErrorDomain
                    code:ZyMaskErrorCodeEmptyInput
                                     userInfo:@{NSLocalizedDescriptionKey:@"No opcode bytes provided"}];
        }
        
        return NO;
    }
    
    return YES;
}

// simple converter from objc to cpp
static zymask::MaskOptions GetMaskOptions(OpcodeMaskOptions options)
{
    zymask::MaskOptions result = zymask::MaskOptions::None;
    if (options & OpcodeMaskOptionSIB)
        result = result | zymask::MaskOptions::SIB;
    if (options & OpcodeMaskOptionMODRM)
        result = result | zymask::MaskOptions::ModRM;
    if (options & OpcodeMaskOptionImm)
        result = result | zymask::MaskOptions::Imm;
    if (options & OpcodeMaskOptionDisp)
        result = result | zymask::MaskOptions::Disp;
    if (options & OpcodeMaskOptionREX)
        result = result | zymask::MaskOptions::REX;
    if (options & OpcodeMaskOptionVEX)
        result = result | zymask::MaskOptions::VEX;
    if (options & OpcodeMaskOptionEVEX)
        result = result | zymask::MaskOptions::EVEX;
    if (options & OpcodeMaskOptionLegacyPrefix)
        result = result | zymask::MaskOptions::LegacyPrefix;

    return result;
}


#pragma mark PUBLIC
NSArray<ZyInstructionInfo *> *ZyMaskInstructionsFromHexString(NSString *input, OpcodeMaskOptions options, NSError **error)
{
    std::vector<ZyanU8> bytes;
    
    if( !ParseHexStringToBytes(input, bytes, error) )
        return nil;
        
    // TODO: std::span implicit conversion here? might be a problem
    // maybe i should construct std::span here instead
    auto instructions = zymask::GetZymaskInstructions(bytes, GetMaskOptions(options));
    
    
    NSMutableArray<ZyInstructionInfo *> *results = [NSMutableArray array];
    
    for (const auto& instr : instructions)
    {
        ZyInstructionInfo *obj = [ZyInstructionInfo new];
        obj.mnemonic = [NSString stringWithUTF8String: instr.mnemonic.c_str()];
        obj.opcodes = [NSString stringWithUTF8String: instr.opcodes.c_str()];
        obj.maskedOpcodes = [NSString stringWithUTF8String: instr.masked_opcodes.c_str()];
        
        [results addObject: obj];
    }
    
    return results;
}

NSArray<NSString *> *ZyMaskedByteTokens(NSArray<ZyInstructionInfo *> *instructions)
{
    NSMutableArray<NSString *> *tokens = [NSMutableArray array];
    NSCharacterSet *separators = [NSCharacterSet whitespaceAndNewlineCharacterSet];

    for (ZyInstructionInfo *info in instructions)
    {
        for (NSString *opbyte in [info.maskedOpcodes ?: @"" componentsSeparatedByCharactersInSet:separators])
        {
            if (opbyte.length > 0)
                [tokens addObject:opbyte];
        }
    }

    return tokens;
}
