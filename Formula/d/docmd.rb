class Docmd < Formula
  desc "Minimal Markdown documentation generator"
  homepage "https://docmd.io"
  url "https://registry.npmjs.org/@docmd/core/-/core-0.10.3.tgz"
  sha256 "a0666b5e1b9a0d87afdbda4027e968688bd61481b24de0dd366db44a4e9296ac"
  license "MIT"

  bottle do
    manifest_sha256 "082b6d8f9f8cdd00b22b235ee9b123728c4d744137347629d19d7195482ac2f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d02dc4c95c7a788fea1989dfae43c15f3531dd552a9e189c0fcade54a931ddb1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d02dc4c95c7a788fea1989dfae43c15f3531dd552a9e189c0fcade54a931ddb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d02dc4c95c7a788fea1989dfae43c15f3531dd552a9e189c0fcade54a931ddb1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2f1a445ad17892f09bcda81e9f63643090629a8a67a6ddd5b55e678240f293be"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2f1a445ad17892f09bcda81e9f63643090629a8a67a6ddd5b55e678240f293be"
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
