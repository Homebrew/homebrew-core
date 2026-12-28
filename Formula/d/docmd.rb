class Docmd < Formula
  desc "Minimal Markdown documentation generator"
  homepage "https://docmd.io"
  url "https://registry.npmjs.org/@docmd/core/-/core-0.11.0.tgz"
  sha256 "ad737e6d63c43d38d9c5688a65e6310c92882397575252b11128209d2c4188c9"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "f92fe7dcda7231db976bdecef298201ce84cb5bf764388039db8b9180a400484"
    sha256 cellar: :any,                 arm64_golden_gate: "c7574eac899db4c6b3498008b2fb7a585a8731b79a5053483552d1a195cd3554"
    sha256 cellar: :any,                 arm64_tahoe:       "c7574eac899db4c6b3498008b2fb7a585a8731b79a5053483552d1a195cd3554"
    sha256 cellar: :any,                 arm64_sequoia:     "c7574eac899db4c6b3498008b2fb7a585a8731b79a5053483552d1a195cd3554"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "198c3cbec8fbb42543e2925161fbf37622bb4265bfb163de4df84fd2e7a00818"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4012e51ce5967717af0871bd0b34a6751620dc654dc6169067c1ecb9cf52b5a9"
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
