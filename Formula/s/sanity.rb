class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.43.1.tgz"
  sha256 "a247a3a5b937d38750fecac111a6be39c4d3f5bbd2ee04dada971a5ae6a315ed"
  license "MIT"

  bottle do
    manifest_sha256 "879052c4b796d8172c6fd828e71d95a3f350cb6f005497c94c2713c8e370330b"
    sha256 cellar: :any, arm64_golden_gate: "77953a7e80002fd9a0301e45a19c551ca411b54b58bdf39c2f16faa5a9d77738"
    sha256 cellar: :any, arm64_tahoe:       "77953a7e80002fd9a0301e45a19c551ca411b54b58bdf39c2f16faa5a9d77738"
    sha256 cellar: :any, arm64_sequoia:     "77953a7e80002fd9a0301e45a19c551ca411b54b58bdf39c2f16faa5a9d77738"
    sha256 cellar: :any, arm64_linux:       "7b38918be9283dd710293245a6275d2dc3ed10f414026de02271a9826eb9db88"
    sha256 cellar: :any, x86_64_linux:      "ee4e7dbeca84ae39de1bc74f661898d153e18eca55d749729368d17c6177db15"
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
