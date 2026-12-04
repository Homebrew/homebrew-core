class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-15.38.0.tgz"
  sha256 "2d92fa882cdc2682a386d2af5a1f2bc819cbe24dfc4beb1f4ca720daef3a08dd"
  license "MIT"

  bottle do
    manifest_sha256 "c708f8bf05b3468374341b786b0e54cef59c8da5064669a10be83f3dada646ec"
    sha256 cellar: :any, arm64_golden_gate: "596748ff6e98a5384206195baed2e2520e874f775c16a08e71ce17e2ef877bd8"
    sha256 cellar: :any, arm64_tahoe:       "596748ff6e98a5384206195baed2e2520e874f775c16a08e71ce17e2ef877bd8"
    sha256 cellar: :any, arm64_sequoia:     "596748ff6e98a5384206195baed2e2520e874f775c16a08e71ce17e2ef877bd8"
    sha256 cellar: :any, arm64_linux:       "1e5f964df17da9dbd5bb570338bde703536ab064f37e6b4c56c203b651065f0b"
    sha256 cellar: :any, x86_64_linux:      "2ef7d766334ce130f99c74b97d31e0c2cd7f9662e74228bfe4caa2adaa62df6e"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/firebase-tools/node_modules"

    # Remove incompatible pre-built `bare-*` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("bare-{buffer,fs,path,os,url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/firebase --version")

    assert_match "Failed to authenticate", shell_output("#{bin}/firebase projects:list", 1)
  end
end
