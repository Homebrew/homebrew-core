class Astgen < Formula
  desc "Generate AST in json format for JS/TS"
  homepage "https://github.com/joernio/astgen-monorepo"
  url "https://github.com/joernio/astgen-monorepo/archive/refs/tags/javascript-astgen/v3.58.0.tar.gz"
  sha256 "a4a5f5f9eae42fdc49998a49908079849f4eaa9b1b562ec118a601d6241d06e8"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/joernio/astgen-monorepo.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^javascript[._-]astgen/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "afd2398f2306c56cc23d00cd6e7a04be48f4ebecd7e44c5abf8325df2c19b063"
    sha256 arm64_golden_gate: "7fc73abb20d6fb1281f7f23be67dbdaab5ee131c323891a13646fbb82bd9f76b"
    sha256 arm64_tahoe:       "97693535a1d692edc0529afb78d5ae88e9d6c7436c5e291e06aa1333ffaf1b82"
    sha256 arm64_sequoia:     "51dc7995a3a41d61c0a1b1666ee68e97dac77d9fa6bf195d36ad684f6ca70b3b"
    sha256 arm64_linux:       "ef672c8b7c852a14e3268baabfc8b9fee81fb6eabd2e97e11a89dbb0fc085101"
    sha256 x86_64_linux:      "2cacd221e25bcd8ffe3f88e067ddeae2526971fd116e1b30961829dd918e3d8c"
  end

  depends_on "bun" => :build

  on_linux do
    depends_on "icu4c@79"
  end

  deny_network_access!

  def fetch
    cd "javascript-astgen" do
      system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    end
  end

  def install
    os = OS.mac? ? "macos" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"

    cd "javascript-astgen" do
      system "bun", "run", "binary"

      bin.install "astgen-#{os}-#{arch}" => "astgen"
    end
  end

  test do
    (testpath/"main.js").write <<~JS
      console.log("Hello, world!");
    JS

    assert_match "Converted AST", shell_output("#{bin}/astgen -t js -i . -o #{testpath}/out")
    assert_match "\"fullName\":\"#{testpath}/main.js\"", (testpath/"out/main.js.json").read
    assert_match '"0:7":"Console"', (testpath/"out/main.js.typemap").read
  end
end
