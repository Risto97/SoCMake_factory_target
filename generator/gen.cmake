
function(gen IP_LIB)
    # Parse keyword arguments
    cmake_parse_arguments(ARG "" "OUTDIR" "" ${ARGN})
    # Check for any unknown argument
    if(ARG_UNPARSED_ARGUMENTS)
        message(FATAL_ERROR "${CMAKE_CURRENT_FUNCTION} passed unrecognized argument "
                "${ARG_UNPARSED_ARGUMENTS}")
    endif()

    alias_dereference(IP_LIB ${IP_LIB})
    get_target_property(BINARY_DIR ${IP_LIB} BINARY_DIR)

    if(NOT ARG_OUTDIR)
        set(ARG_OUTDIR ${BINARY_DIR}/${IP_LIB}_${CMAKE_CURRENT_FUNCTION})
    endif()
    make_directory(${ARG_OUTDIR})

    get_ip_sources(SOURCES ${IP_LIB} JSON)

    find_python3()
    set(__CMD ${Python3_EXECUTABLE} ${CMAKE_CURRENT_FUNCTION_LIST_DIR}/gen.py
        ${SOURCES} ${ARG_OUTDIR}
        )

    # Add the generated files, here better include .cmake file
    set(gen_cmake "${ARG_OUTDIR}/files.cmake")
    if(NOT EXISTS "${gen_cmake}")
        file(TOUCH "${gen_cmake}")
    endif()
    include("${gen_cmake}")

    # Stamp files
    set(cfg_stamp_file "${ARG_OUTDIR}/.retrigger.stamp")
    set(stamp_file "${ARG_OUTDIR}/.stamp.stamp")

    # The command and target to run the generator
    set(DESCRIPTION "Run gen.py")
    add_custom_command(
        OUTPUT ${gen_cmake} ${stamp_file}
        COMMAND ${__CMD}
        COMMAND touch ${stamp_file}
        DEPENDS ${SOURCES}
        COMMENT ${DESCRIPTION}
        COMMAND_EXPAND_LISTS
    )
    add_custom_target(
        ${IP_LIB}_${CMAKE_CURRENT_FUNCTION}
        DEPENDS ${gen_cmake} ${stamp_file} ${cfg_stamp_file}
    )
    set_property(TARGET ${IP_LIB}_${CMAKE_CURRENT_FUNCTION} PROPERTY DESCRIPTION ${DESCRIPTION})
    add_dependencies(${IP_LIB} ${IP_LIB}_${CMAKE_CURRENT_FUNCTION})


    # The additional command to regenerate CMake when main target gets run
    add_custom_command(
        OUTPUT ${cfg_stamp_file}
        DEPENDS ${gen_cmake}
        COMMAND ${CMAKE_COMMAND} -E touch ${cfg_stamp_file}
        COMMAND ${CMAKE_COMMAND} ${CMAKE_BINARY_DIR} -DFETCHCONTENT_FULLY_DISCONNECTED=ON
        COMMENT "Re-running CMake because ${gen_cmake} changed"
        )
    set(FETCHCONTENT_FULLY_DISCONNECTED OFF CACHE BOOL "asd" FORCE)

endfunction()

