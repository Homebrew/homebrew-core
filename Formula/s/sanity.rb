class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.37.2.tgz"
  sha256 "c6c8475b0a98cd133482e8d79f94710bfb7df3ce566467f4ffc7d8cbe1aea7ef"
  license "MIT"

  bottle do
    manifest_sha256 "38ed022e866c1327d866a4427c2e41f15108368fb1bf8d2f8d202812cdfeb0e7"
    sha256 cellar: :any, arm64_golden_gate: "3d606ff23474293f00b71683958b8397add8eed3625edb40e628c5379dfc430c"
    sha256 cellar: :any, arm64_tahoe:       "3d606ff23474293f00b71683958b8397add8eed3625edb40e628c5379dfc430c"
    sha256 cellar: :any, arm64_sequoia:     "3d606ff23474293f00b71683958b8397add8eed3625edb40e628c5379dfc430c"
    sha256 cellar: :any, arm64_linux:       "70f93a3559febd0e3b9c89ee2e0a3e7c1738e1559386cec86cf767c1831ed4e2"
    sha256 cellar: :any, x86_64_linux:      "374e9637fba0be6d057a16479c928ecd712143eb5222c7fb7d5d7fd3c85b4fdb"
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
