#! /bin/bash

set -exuo pipefail

rm -rf build dist *.egg-info

source .cross-venv/bin/activate

# For zstd, boring-sys2
export WASIXCC_WASM_EXCEPTIONS=yes
export WASIXCC_PIC=yes
export CC_wasm32_wasmer_wasi_dl=wasixcc
export CXX_wasm32_wasmer_wasi_dl=wasix++

# Set this to the name of the wasix toolchain you have locally
# if you're not building your toolchain from source.
rustup override set wasix-dev

export CARGO_BUILD_TARGET=wasm32-wasmer-wasi-dl
export RUSTFLAGS="-C link-arg=-Bsymbolic"
python -m build --wheel . --no-isolation

cd dist
mkdir -p temp
unzip primp-0.15.0-cp38-abi3-any.whl -d temp
wasm-opt \
  temp/primp/primp.abi3.so \
  -o temp/primp/primp.abi3.so \
  --emit-exnref \
  --enable-threads --enable-mutable-globals --enable-bulk-memory \
  --enable-bulk-memory-opt --enable-exception-handling \
  --no-validation
rm primp-0.15.0-cp38-abi3-any.whl
cd temp
zip -r ../primp-0.15.0-cp313-cp313-wasix_wasm32.whl ./
cd ..
rm -rf temp