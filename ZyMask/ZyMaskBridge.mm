//
//
// ZyMaskBridge.hpp
// ZyMaskOSX
//
// Created by Shannon


#include "ZyMaskBridge.h"
#include "ZyMask.hpp"


@implementation ZyInstructionInfo
@end



static BOOL ParseHexStringToBytes(NSString *input, std::vector<ZyanU8>& outBytes, NSError **error)
{
    outBytes.clear();
    
    if(input == nil || input.length == 0)
    {
        if(error)
        {
            *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                    code:69
                    userInfo:@{NSLocalizedDescriptionKey:@"No opcode bytes provided"}];
        }
        
        return NO;
    }
    
    NSArray<NSString *> *tokens = [input componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    for(NSString *token in tokens)
    {
        if(token.length == 0)
            continue;
        
        // allow both "9090" and "90 90"
        if(token.length % 2 != 0)
        {
            if(error)
            {
                *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                        code:420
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
                    *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                            code:1337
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
            *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                    code:42
                                     userInfo:@{NSLocalizedDescriptionKey:@"No opcode detected"}];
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
