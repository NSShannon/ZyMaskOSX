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

    enum class MaskOptions : uint32_t
    {
        None  = 0,
        SIB   = 1 << 0,
        ModRM = 1 << 1,
        Imm   = 1 << 2,
        Disp  = 1 << 3,
        REX   = 1 << 4,
        VEX          = 1 << 5,
        EVEX         = 1 << 6,
        LegacyPrefix = 1 << 7,
    };

    inline MaskOptions operator|( MaskOptions a, MaskOptions b )
    {
        return static_cast<MaskOptions>(static_cast<uint32_t>( a ) | static_cast<uint32_t>( b ) );
    }

    inline MaskOptions operator&( MaskOptions a, MaskOptions b )
    {
        return static_cast<MaskOptions>(static_cast<uint32_t>( a ) & static_cast<uint32_t>( b ) );
    }

    inline bool HasFlag( MaskOptions opts, MaskOptions flag )
    {
        return ( opts & flag ) != MaskOptions::None;
    }


    std::vector<InstructionInfo> GetZymaskInstructions( std::span<const ZyanU8> raw_bytes,
                                                       MaskOptions opts = MaskOptions::None );
}



#endif /* ZyMask_hpp */
