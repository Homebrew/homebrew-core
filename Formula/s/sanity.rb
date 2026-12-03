class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.37.1.tgz"
  sha256 "fa7b46f1327ad164f894923ad7ab75c682fdef7235dfe77fa65c879fe2039ce5"
  license "MIT"

  bottle do
    manifest_sha256 "76d7650dca1067976bb8df9ac1a48de0e098d20af7ba0e6df21bbdd438d6a65c"
    sha256 cellar: :any, arm64_golden_gate: "d1d2a9f8fffeebec2f515b43ec7bbba422fa9648ea717f45f2214b44bc5042ee"
    sha256 cellar: :any, arm64_tahoe:       "d1d2a9f8fffeebec2f515b43ec7bbba422fa9648ea717f45f2214b44bc5042ee"
    sha256 cellar: :any, arm64_sequoia:     "d1d2a9f8fffeebec2f515b43ec7bbba422fa9648ea717f45f2214b44bc5042ee"
    sha256 cellar: :any, arm64_linux:       "6a658426ca99c0d744e89a1bbf42ebb2c68db84a2d47e6d0725d0e04cbd2e2ad"
    sha256 cellar: :any, x86_64_linux:      "0175733205db78f590cb5f33a3147ed8c2a6c8e331d40ad091251d0266ed7fe9"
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
