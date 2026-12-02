class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.37.0.tgz"
  sha256 "23a23a8b1147f24e686d7d0b7ea19b58a67dd170023e8bc2533fae0d6c446994"
  license "MIT"

  bottle do
    manifest_sha256 "7567282946afbe924b56809542c3d92f28f7b505838902e5549740c5b844c437"
    sha256 cellar: :any, arm64_golden_gate: "4ca422021554e2300d8b3fa05b1e2438d955251dd3b3ee493987dd1b2cdd4c5a"
    sha256 cellar: :any, arm64_tahoe:       "4ca422021554e2300d8b3fa05b1e2438d955251dd3b3ee493987dd1b2cdd4c5a"
    sha256 cellar: :any, arm64_sequoia:     "4ca422021554e2300d8b3fa05b1e2438d955251dd3b3ee493987dd1b2cdd4c5a"
    sha256 cellar: :any, arm64_linux:       "7d54cdcf2495a3b29128f15d702f6ead3f2da032c093c42d77292a8d0549ad52"
    sha256 cellar: :any, x86_64_linux:      "fe51f396615c2592eef4cf2d4eb4f0f5a6b6b53a9c5a6e83deff11acf7687da6"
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
