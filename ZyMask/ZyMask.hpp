//
//
// ZyMask.hpp
// ZyMaskOSX
//
// Created by Shannon
        

#ifndef ZyMask_hpp
#define ZyMask_hpp

#include <Zydis/Zydis.h>
#include <vector>
#include <string>
#include <span>

namespace zymask
{
    struct InstructionInfo
    {
        std::string mnemonic;
        std::string opcodes;
        std::string masked_opcodes;
    };

    std::vector<InstructionInfo> GetZymaskInstructions( std::span<const ZyanU8> raw_bytes, bool mask_modrm = false, bool mask_sib = true );
}



#endif /* ZyMask_hpp */
