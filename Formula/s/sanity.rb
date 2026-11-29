class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.36.0.tgz"
  sha256 "0837c3a5c77849b027d1fa6484ab7942e159534ff39390e7ad8037f8c75eb399"
  license "MIT"

  bottle do
    manifest_sha256 "48e6d51e9f2c1dbff0927cda194bfe63e39e0127ddfcca5b0b4e387f85c9f87a"
    sha256 cellar: :any, arm64_golden_gate: "5cba2fe2bd9f0e6bdb40feb0f95dcc54f85469693dec8e7d99cfd4bc44ba2f8a"
    sha256 cellar: :any, arm64_tahoe:       "5cba2fe2bd9f0e6bdb40feb0f95dcc54f85469693dec8e7d99cfd4bc44ba2f8a"
    sha256 cellar: :any, arm64_sequoia:     "5cba2fe2bd9f0e6bdb40feb0f95dcc54f85469693dec8e7d99cfd4bc44ba2f8a"
    sha256 cellar: :any, arm64_linux:       "888f137b7e99b763f8eebf28ebd98b1f5fb338ce07fbf9930e578068d5571b02"
    sha256 cellar: :any, x86_64_linux:      "9ae0802dc0cbca52ef5068b1fe9e748ea7c0d413c4023884ff6881bb5e25eacc"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@sanity/cli/node_modules"
    # Remove incompatible pre-built `bare-fs`/`bare-path`/`bare-os`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-buffer,bare-fs,bare-path,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    ENV["HOME"] = testpath
    ENV["CI"] = "1"
    ENV.delete "SANITY_AUTH_TOKEN"

    output = shell_output("#{bin}/sanity debug")
    assert_match "Not logged in", output
    assert_match "No project found", output
  end
end
