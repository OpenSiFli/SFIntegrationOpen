
#!/bin/bash

set -e

# 切换到脚本所在目录
cd "$(dirname "$0")"

echo "========== Protobuf Swift Code Generation =========="

# 1. 清理并重建 output 目录
rm -rf output
mkdir -p output

echo "[1/2] Output directory recreated."

# 2. 查找所有 proto 文件并生成 Swift 文件
find . -name "*.proto" -not -path "./output/*" -print0 | while IFS= read -r -d '' file; do
    echo "Generating: $file"

    protoc \
        --proto_path=. \
        --swift_out=output \
        "$file"
done

echo "[2/2] Swift code generation completed."

echo "Output directory: $(pwd)/output"
echo "===================================================="
