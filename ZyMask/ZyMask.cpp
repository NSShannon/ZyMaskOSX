//
//
// ZyMask.cpp
// ZyMaskOSX
//
// Created by Shannon
        

#include "ZyMask.hpp"
#include <format>

namespace
{

    // can't use std::span<bool>
    std::string FormatBytes( std::span<const ZyanU8> bytes, const std::vector<bool>& mask )
    {
        if (bytes.empty())
            return {};

        std::string result;
        result.reserve( bytes.size() * 3 );

        bool use_mask = !mask.empty();

        for ( size_t i = 0; i < bytes.size(); ++i )
        {
            if ( use_mask && i < mask.size() && mask[i] )
                result.append("?? ");
            else
                std::format_to( std::back_inserter(result), "{:02X} ", bytes[i] );
            
        }

        if ( !result.empty() )
            result.pop_back();

        return result;
    }

    std::string GetMaskedOpsForInstruction( const ZydisDisassembledInstruction& instr,
                                           std::span<const ZyanU8> raw_bytes, zymask::MaskOptions opts )
    {
        using namespace zymask;
        const ZyanU8 length = instr.info.length;
        std::vector<bool> byte_mask( length, false );
        constexpr int modrm_size = 8;
        constexpr int sib_size = 8;
        constexpr int byte_size = 8;
        constexpr int evex_size = 4;

        auto mark_range = [&]( const auto offset, const auto size_bits )
        {
            if ( size_bits == 0 ) return;
            ZyanU8 size_bytes = size_bits / byte_size;
            for ( ZyanUSize i = 0; i < size_bytes; ++i )
                byte_mask[offset + i] = true;
        };

        if ( HasFlag( opts, MaskOptions::SIB ) && ( instr.info.attributes & ZYDIS_ATTRIB_HAS_SIB ) )
            mark_range( instr.info.raw.sib.offset, sib_size );

        if ( HasFlag( opts, MaskOptions::ModRM ) && (instr.info.attributes & ZYDIS_ATTRIB_HAS_MODRM ) )
            mark_range( instr.info.raw.modrm.offset, modrm_size );

        if ( HasFlag( opts, MaskOptions::Disp ) )
            mark_range( instr.info.raw.disp.offset, instr.info.raw.disp.size );

        if ( HasFlag( opts, MaskOptions::Imm ) )
        {
            for ( const auto& imm : instr.info.raw.imm )
                mark_range( imm.offset, imm.size );
        }

        if ( HasFlag( opts, MaskOptions::REX ) && ( instr.info.attributes & ZYDIS_ATTRIB_HAS_REX ) )
            mark_range( instr.info.raw.rex.offset, byte_size );

        if ( HasFlag( opts, MaskOptions::VEX ) && ( instr.info.attributes & ZYDIS_ATTRIB_HAS_VEX ) )
            mark_range( instr.info.raw.vex.offset, instr.info.raw.vex.size * byte_size );

        if ( HasFlag( opts, MaskOptions::EVEX ) && ( instr.info.attributes & ZYDIS_ATTRIB_HAS_EVEX ) )
            mark_range( instr.info.raw.evex.offset, evex_size * byte_size );

        if ( HasFlag( opts, MaskOptions::LegacyPrefix ) )
        {
            //  4 legacy prefix groups:
            //   segment:      26 2E 36 3E 64 65
            //   lock/rep:     F0 F2 F3
            //   operand size: 66
            //   address size: 67
            constexpr ZyanU8 legacy_prefix_values[] =
            {
                0x26, 0x2E, 0x36, 0x3E, 0x64, 0x65,
                0xF0, 0xF2, 0xF3,
                0x66,
                0x67,
            };

            for ( ZyanU8 i = 0; i < instr.info.raw.prefix_count; ++i )
            {
                const ZyanU8 val = instr.info.raw.prefixes[i].value;
                for ( const auto pfx : legacy_prefix_values )
                {
                    if ( val == pfx )
                    {
                        mark_range( i, byte_size );
                        break;
                    }
                }
            }
        }

        return FormatBytes( raw_bytes, byte_mask );
    }

}


std::vector<zymask::InstructionInfo> zymask::GetZymaskInstructions( std::span<const ZyanU8> raw_bytes, MaskOptions opts )
{
    ZydisDisassembledInstruction cur_instruction;
    ZyanUSize offset = 0;
    std::vector<zymask::InstructionInfo> instructions;

    while ( ZYAN_SUCCESS( ZydisDisassembleIntel(
        ZYDIS_MACHINE_MODE_LONG_64,
        0, // runtime address
        raw_bytes.data() + offset,
        raw_bytes.size() - offset,
        &cur_instruction
    ) ) )
    {
        zymask::InstructionInfo cur_info;
        
        const auto bytes = raw_bytes.subspan( offset, cur_instruction.info.length );
        std::string hex_string;

        hex_string.reserve( bytes.size() * 3 );
        
        for( auto i = 0; i < bytes.size(); ++i )
            hex_string += std::format( "{:02X} ", bytes[i] );
    
        hex_string.pop_back();
        auto masked_opcodes = GetMaskedOpsForInstruction( cur_instruction, raw_bytes.subspan(offset, cur_instruction.info.length), opts );

        instructions.push_back({
            .mnemonic = std::string( cur_instruction.text ),
            .opcodes = std::move( hex_string ),
            .masked_opcodes = std::move( masked_opcodes )

        });
        offset += cur_instruction.info.length;
    }

    return instructions;
}

