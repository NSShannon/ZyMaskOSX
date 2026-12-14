//
//
// MachO.cpp
// ZyMaskOSX
//
// Created by Shannon


#include "MachO.hpp"

#include <mach-o/fat.h>
#include <mach-o/loader.h>
#include <mach/machine.h>

#include <bit>
#include <cstring>
#include <format>
#include <optional>

namespace
{
    constexpr uint32_t max_fat_archs = 64;

    bool InBounds( std::span<const uint8_t> data, uint64_t offset, uint64_t size )
    {
        return size <= data.size() && offset <= data.size() - size;
    }

    template <typename T>
    std::optional<T> Read( std::span<const uint8_t> data, uint64_t offset )
    {
        if ( !InBounds( data, offset, sizeof( T ) ) )
            return std::nullopt;

        T value;
        std::memcpy( &value, data.data() + offset, sizeof( T ) );
        return value;
    }

    template <typename T>
    T FromBigEndian( T value )
    {
        if constexpr ( std::endian::native == std::endian::little )
            return std::byteswap( value );
        else
            return value;
    }

    std::string FixedString( const char* chars, size_t max_length )
    {
        return std::string( chars, strnlen( chars, max_length ) );
    }

    std::string ArchName( cpu_type_t cpu_type, cpu_subtype_t cpu_subtype )
    {
        const auto subtype = cpu_subtype & ~CPU_SUBTYPE_MASK;

        switch ( cpu_type )
        {
            case CPU_TYPE_X86_64:
                return subtype == CPU_SUBTYPE_X86_64_H ? "x86_64h" : "x86_64";
            case CPU_TYPE_X86:
                return "i386";
            case CPU_TYPE_ARM64:
                return subtype == CPU_SUBTYPE_ARM64E ? "arm64e" : "arm64";
            case CPU_TYPE_ARM64_32:
                return "arm64_32";
            case CPU_TYPE_ARM:
                return "arm";
            default:
                return std::format( "cpu {:#x}", static_cast<uint32_t>( cpu_type ) );
        }
    }

    bool IsZeroFill( uint32_t flags )
    {
        const uint32_t type = flags & SECTION_TYPE;
        return type == S_ZEROFILL || type == S_GB_ZEROFILL || type == S_THREAD_LOCAL_ZEROFILL;
    }

    std::expected<std::vector<zymask::macho::Slice>, std::string> GetFatSlices( std::span<const uint8_t> file, bool is_64 )
    {
        const auto header = Read<fat_header>( file, 0 );
        if ( !header )
            return std::unexpected( "Truncated universal header" );

        const uint32_t count = FromBigEndian( header->nfat_arch );
        if ( count == 0 || count > max_fat_archs )
            return std::unexpected( std::format( "Invalid architecture count ({})", count ) );

        const uint64_t arch_size = is_64 ? sizeof( fat_arch_64 ) : sizeof( fat_arch );
        std::vector<zymask::macho::Slice> slices;
        slices.reserve( count );

        for ( uint32_t i = 0; i < count; ++i )
        {
            const uint64_t arch_offset = sizeof( fat_header ) + i * arch_size;
            zymask::macho::Slice slice;

            if ( is_64 )
            {
                const auto arch = Read<fat_arch_64>( file, arch_offset );
                if ( !arch )
                    return std::unexpected( "Truncated architecture table" );

                slice = {
                    .arch = ArchName( FromBigEndian( arch->cputype ), FromBigEndian( arch->cpusubtype ) ),
                    .offset = FromBigEndian( arch->offset ),
                    .size = FromBigEndian( arch->size ),
                };
            }
            else
            {
                const auto arch = Read<fat_arch>( file, arch_offset );
                if ( !arch )
                    return std::unexpected( "Truncated architecture table" );

                slice = {
                    .arch = ArchName( FromBigEndian( arch->cputype ), FromBigEndian( arch->cpusubtype ) ),
                    .offset = FromBigEndian( arch->offset ),
                    .size = FromBigEndian( arch->size ),
                };
            }

            if ( !InBounds( file, slice.offset, slice.size ) )
                return std::unexpected( std::format( "{} slice lies outside the file", slice.arch ) );

            slices.push_back( std::move( slice ) );
        }

        return slices;
    }
}


std::expected<std::vector<zymask::macho::Slice>, std::string> zymask::macho::GetSlices( std::span<const uint8_t> file )
{
    const auto magic = Read<uint32_t>( file, 0 );
    if ( !magic )
        return std::unexpected( "File is too small to be a Mach-O binary" );

    switch ( *magic )
    {
        case FAT_CIGAM:
            return GetFatSlices( file, false );
        case FAT_CIGAM_64:
            return GetFatSlices( file, true );
        case MH_MAGIC_64:
        {
            const auto header = Read<mach_header_64>( file, 0 );
            if ( !header )
                return std::unexpected( "Truncated Mach-O header" );

            return std::vector<Slice>{ {
                .arch = ArchName( header->cputype, header->cpusubtype ),
                .offset = 0,
                .size = file.size(),
            } };
        }
        case MH_MAGIC:
            return std::unexpected( "32-bit Mach-O binaries are not supported" );
        case MH_CIGAM:
        case MH_CIGAM_64:
            return std::unexpected( "Big-endian Mach-O binaries are not supported" );
        default:
            return std::unexpected( "Not a Mach-O binary" );
    }
}

std::expected<std::vector<zymask::macho::Section>, std::string> zymask::macho::GetSections( std::span<const uint8_t> slice )
{
    const auto header = Read<mach_header_64>( slice, 0 );
    if ( !header )
        return std::unexpected( "Truncated Mach-O header" );

    if ( header->magic != MH_MAGIC_64 )
        return std::unexpected( "Only 64-bit little-endian slices are supported" );

    const uint64_t commands_start = sizeof( mach_header_64 );
    if ( !InBounds( slice, commands_start, header->sizeofcmds ) )
        return std::unexpected( "Load commands extend past the end of the file" );

    const uint64_t commands_end = commands_start + header->sizeofcmds;
    std::vector<Section> sections;
    std::vector<bool> executable_segment_flags;
    bool any_instruction_flags = false;
    uint64_t offset = commands_start;

    for ( uint32_t i = 0; i < header->ncmds; ++i )
    {
        const auto command = Read<load_command>( slice, offset );
        if ( !command || command->cmdsize < sizeof( load_command ) || command->cmdsize > commands_end - offset )
            return std::unexpected( std::format( "Malformed load command #{}", i ) );

        if ( command->cmd == LC_SEGMENT_64 )
        {
            const auto segment = Read<segment_command_64>( slice, offset );
            if ( !segment || command->cmdsize < sizeof( segment_command_64 ) )
                return std::unexpected( std::format( "Malformed segment command #{}", i ) );

            const uint64_t section_bytes = static_cast<uint64_t>( segment->nsects ) * sizeof( section_64 );
            if ( section_bytes > command->cmdsize - sizeof( segment_command_64 ) )
                return std::unexpected( std::format( "Segment {} declares too many sections", FixedString( segment->segname, sizeof( segment->segname ) ) ) );

            const bool segment_executable = ( segment->initprot & VM_PROT_EXECUTE ) != 0;

            for ( uint32_t s = 0; s < segment->nsects; ++s )
            {
                const auto section = Read<section_64>( slice, offset + sizeof( segment_command_64 ) + s * sizeof( section_64 ) );
                if ( !section )
                    return std::unexpected( "Truncated section header" );

                if ( IsZeroFill( section->flags ) || section->size == 0 || !InBounds( slice, section->offset, section->size ) )
                    continue;

                const bool has_instructions = ( section->flags & ( S_ATTR_PURE_INSTRUCTIONS | S_ATTR_SOME_INSTRUCTIONS ) ) != 0;
                if ( has_instructions )
                    any_instruction_flags = true;

                sections.push_back({
                    .segment = FixedString( section->segname, sizeof( section->segname ) ),
                    .name = FixedString( section->sectname, sizeof( section->sectname ) ),
                    .address = section->addr,
                    .file_offset = section->offset,
                    .size = section->size,
                    .executable = has_instructions,
                });
                executable_segment_flags.push_back( segment_executable );
            }
        }

        offset += command->cmdsize;
    }

    if ( !any_instruction_flags )
    {
        for ( size_t i = 0; i < sections.size(); ++i )
            sections[i].executable = executable_segment_flags[i];
    }

    return sections;
}
