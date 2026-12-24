class Docmd < Formula
  desc "Minimal Markdown documentation generator"
  homepage "https://docmd.io"
  url "https://registry.npmjs.org/@docmd/core/-/core-0.11.0.tgz"
  sha256 "ad737e6d63c43d38d9c5688a65e6310c92882397575252b11128209d2c4188c9"
  license "MIT"

  bottle do
    manifest_sha256 "d923c034f58762bab86194bb77affc07b9dc223616605b88221d11368f3ea8f0"
    sha256 cellar: :any,                 arm64_golden_gate: "b274eeb3b44f0ed9478aa8cfdcda7ad7c7ef8dbf8a6e4ea64e2bdfb74911b1c9"
    sha256 cellar: :any,                 arm64_tahoe:       "b274eeb3b44f0ed9478aa8cfdcda7ad7c7ef8dbf8a6e4ea64e2bdfb74911b1c9"
    sha256 cellar: :any,                 arm64_sequoia:     "b274eeb3b44f0ed9478aa8cfdcda7ad7c7ef8dbf8a6e4ea64e2bdfb74911b1c9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e29da646411f5dad024c2c78dabffc54444f87509f04bc98f6bd811446d71a69"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a6628ef7851c8762413dfb699931596ddeccf32b89d1d7b950af9bb0c13baf94"
  end

  depends_on "esbuild" # for prebuilt binaries
  depends_on "node"

  on_linux do
    depends_on "xsel"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove pre-built binaries
    rm_r(libexec/"lib/node_modules/@docmd/core/node_modules/@esbuild")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/docmd --version")

    system bin/"docmd", "init"
    assert_path_exists testpath/"docmd.config.json"
    assert_match 'title: "Quick Start"', (testpath/"docs/index.md").read
  end
end
