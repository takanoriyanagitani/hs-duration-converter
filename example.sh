#!/bin/sh

set -e

# Find the project root to locate the executable and examples
# This makes the script runnable from any directory
ROOT_DIR=$(git rev-parse --show-toplevel)

# Converter function
converter() {
    cat /dev/stdin | cabal exec hs-duration-converter
}

# --- Example Functions ---

ex1_ok() {
    echo "--- Running ex1_ok: 1500ms -> 1.5s ---"
    cat "$ROOT_DIR/examples/ex1_ok.json" | converter
}

ex2_ok() {
    echo "--- Running ex2_ok: 1h -> 3600s ---"
    cat "$ROOT_DIR/examples/ex2_ok.json" | converter
}

ex3_ng_invalid_unit() {
    echo "--- Running ex3_ng_invalid_unit: 'years' is not a valid unit ---"
    # We expect this to fail, so we temporarily disable 'set -e'
    set +e
    cat "$ROOT_DIR/examples/ex3_ng_invalid_unit.json" | converter
    if [ $? -eq 0 ]; then
        echo "ERROR: Example ex3_ng_invalid_unit was expected to fail, but succeeded."
        exit 1
    fi
    set -e
    echo "OK: Example failed as expected."
}

ex4_ng_invalid_json() {
    echo "--- Running ex4_ng_invalid_json: Malformed JSON ---"
    set +e
    cat "$ROOT_DIR/examples/ex4_ng_invalid_json.json" | converter
    if [ $? -eq 0 ]; then
        echo "ERROR: Example ex4_ng_invalid_json was expected to fail, but succeeded."
        exit 1
    fi
    set -e
    echo "OK: Example failed as expected."
}

# --- Main Logic ---

# A list of all available example functions
ALL_EXAMPLES="ex1_ok ex2_ok ex3_ng_invalid_unit ex4_ng_invalid_json"

# If no arguments are provided, run all examples
if [ $# -eq 0 ]; then
    TARGET_EXAMPLES=$ALL_EXAMPLES
else
    TARGET_EXAMPLES=$@
fi

# Run the selected examples
for example in $TARGET_EXAMPLES; do
    if type "$example" >/dev/null 2>&1; then
        $example
    else
        echo "WARNING: Example '$example' not found. Skipping."
    fi
done

echo
echo "All selected examples completed."
