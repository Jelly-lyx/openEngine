add_test(NAME sample_hello_output COMMAND sample_hello)
set_tests_properties(sample_hello_output PROPERTIES
    PASS_REGULAR_EXPRESSION "Hello, World!"
)
