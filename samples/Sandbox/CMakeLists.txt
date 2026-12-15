project(Sandbox)

file(GLOB_RECURSE SOURCES
	src/*
)

add_executable(${PROJECT_NAME}
		${SOURCES})

target_include_directories(${PROJECT_NAME}
	PUBLIC
		${PROJECT_SOURCE_DIR}/src
)

target_link_libraries(${PROJECT_NAME} PUBLIC PrismEngine::Runtime)

set_property(TARGET Sandbox PROPERTY VS_DEBUGGER_WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}")

if(WIN32 AND TARGET DXC)

	get_target_property(DXC_DLL DXC DXC_RUNTIME_DLL)
	get_target_property(DXC_DXIL_DLL DXC DXC_DXIL_DLL)

	add_custom_command(
			TARGET ${PROJECT_NAME} POST_BUILD

			COMMAND ${CMAKE_COMMAND} -E copy_if_different
			"${DXC_DLL}"
			"$<TARGET_FILE_DIR:${PROJECT_NAME}>"

			COMMAND ${CMAKE_COMMAND} -E copy_if_different
			"${DXC_DXIL_DLL}"
			"$<TARGET_FILE_DIR:${PROJECT_NAME}>"

			COMMENT "Deploying DXC runtime"
			VERBATIM
	)
endif()

add_custom_command(
	TARGET ${PROJECT_NAME} POST_BUILD
	COMMAND ${CMAKE_COMMAND} -E echo "start $<TARGET_FILE:${PROJECT_NAME}> -wo ${PROJECT_SOURCE_DIR} " > "${PROJECT_SOURCE_DIR}/Run${PROJECT_NAME}-$<CONFIG>.bat"
)
