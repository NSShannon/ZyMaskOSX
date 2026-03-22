//
//
// ZyMaskBridge.hpp
// ZyMaskOSX
//
// Created by Shannon


#include "ZyMaskBridge.h"
#include "ZyMask.hpp"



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
        
        if(token.length != 2)
        {
            if(error)
            {
                *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                        code:420
                        userInfo:@{NSLocalizedDescriptionKey:@"Invalid opcode"}];
            }
            
            return NO;
        }
        
        unsigned int value = 0;
        NSScanner *scanner = [NSScanner scannerWithString:token];
        
        if(![scanner scanHexInt: &value])
        {
            if (error)
            {
                *error = [NSError errorWithDomain:@"ZyMaskErrorDomain"
                        code:1337
                        userInfo:@{
                    NSLocalizedDescriptionKey:
                        [NSString stringWithFormat:@"Failed to format token %@", token]
                }];
            }
            
            return NO;
        }
        
        outBytes.push_back(static_cast<ZyanU8>(value));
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







NSArray<NSString *> *ZyMaskInstructionsFromHexString(NSString *input, NSError **error)
{
    std::vector<ZyanU8> bytes;
    
    // parse hex
    if(!ParseHexStringToBytes(input, bytes, error))
    {
        return nil;
    }
    
    
    //[input stringByReplacingOccurrencesOfString:@" " withString:@""];
    

    auto instructions = zymask::GetZymaskInstructions(bytes);
    
    NSMutableArray *results = [NSMutableArray array];
    
    for(const auto& instr : instructions)
    {
        [results addObject:[NSString stringWithUTF8String: instr.masked_opcodes.c_str()]];
    }
    
    return results;
}

