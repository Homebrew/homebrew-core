class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.38.1.tgz"
  sha256 "62f0bc862fc55a91bfb8ffff177d91222e0688bcf9202d9736cb6e7481e6c955"
  license "MIT"

  bottle do
    manifest_sha256 "f08399a30e8de5f5d6db886e99b26285625e03eabde649a4886b77d4a170ff7c"
    sha256 cellar: :any, arm64_golden_gate: "0b2bea75a90ca3ea1631eb67fa9e3bc85ab4699cedc966259b6c2eca19e0ef79"
    sha256 cellar: :any, arm64_tahoe:       "0b2bea75a90ca3ea1631eb67fa9e3bc85ab4699cedc966259b6c2eca19e0ef79"
    sha256 cellar: :any, arm64_sequoia:     "17175873ed1329822afe524a8bf118f90a5021b24e4472f615e936907855ef16"
    sha256 cellar: :any, arm64_linux:       "b972fe182fad9b19c79760edf9d3f558dfa356905570169fc98f957c14f51735"
    sha256 cellar: :any, x86_64_linux:      "41b7a7b33fe1730f184efe1c599b6555b43601bcdbc6ee823091b79afb338ca5"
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
