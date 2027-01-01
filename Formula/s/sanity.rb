class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.45.4.tgz"
  sha256 "59244b66af6136b73823ab72236390e83ee85badce61196ca1c6645a6cb48cef"
  license "MIT"

  bottle do
    manifest_sha256 "2ed71f00d93bf5f9ed45797168da7ff8cbf998a0ca1fde82367c767ef5303a3e"
    sha256 cellar: :any, arm64_golden_gate: "cced70f478994548a512ee86ebc498839e90719c93f749b49ddc9d4d32efe6d1"
    sha256 cellar: :any, arm64_tahoe:       "cced70f478994548a512ee86ebc498839e90719c93f749b49ddc9d4d32efe6d1"
    sha256 cellar: :any, arm64_sequoia:     "cced70f478994548a512ee86ebc498839e90719c93f749b49ddc9d4d32efe6d1"
    sha256 cellar: :any, arm64_linux:       "5127a310abde1bb31a8880a30efe7a246098886ec08630df8954c303c96ca86a"
    sha256 cellar: :any, x86_64_linux:      "c920c85763fca58bccae68eee637c1a889cd06982452ea9f0bbfc82bda3a5980"
  end

  depends_on "node"

  allow_network_access! :build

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
