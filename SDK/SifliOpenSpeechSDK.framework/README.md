# swift proto buf安装

## Brew

brew install protobuf

## protoc-gen-swift

git clone https://github.com/apple/swift-protobuf.git
cd swift-protobuf
swift build -c release

sudo cp .build/arm64-apple-macosx/release/protoc-gen-swift /opt/homebrew/bin/

- 验证安装

which protoc-gen-swift

protoc-gen-swift --version
