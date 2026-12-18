class FirebaseCli < Formula
  desc "Firebase command-line tools"
  homepage "https://firebase.google.com/docs/cli/"
  url "https://registry.npmjs.org/firebase-tools/-/firebase-tools-16.0.0.tgz"
  sha256 "7ffb9e0df9da38da88393287800c344299d1adef90aee47cfbbe38f35d9d4df9"
  license "MIT"

  bottle do
    manifest_sha256 "f674d87ef3e1b998d348fd4b6b0fdca93c963b8fee3b477dd47686e7b636f919"
    sha256 cellar: :any, arm64_golden_gate: "391a897be9464bb4a0fac632aec6e361eabde3f7220873d9f581e623d2b57665"
    sha256 cellar: :any, arm64_tahoe:       "391a897be9464bb4a0fac632aec6e361eabde3f7220873d9f581e623d2b57665"
    sha256 cellar: :any, arm64_sequoia:     "391a897be9464bb4a0fac632aec6e361eabde3f7220873d9f581e623d2b57665"
    sha256 cellar: :any, arm64_linux:       "9010e66c9edfc26879840aa9b70aefffb0b706fe7ab3774299f44ef5122bfbce"
    sha256 cellar: :any, x86_64_linux:      "202bcfe8a8cd9c4d0a5f3f0da46c151469106f00b2eaf52c07b90aa55cbc6958"
  end

  depends_on "node"

  allow_network_access! :build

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
