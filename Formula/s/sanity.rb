class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.42.0.tgz"
  sha256 "d092b9aa8237575ec722722f611d498baa0dc5421b7cc7659073261eb79434dd"
  license "MIT"

  bottle do
    manifest_sha256 "b76940a6c8ee3dda0c0f0f9efabfb76c39f5b2794facc68f9e6b6888bc372677"
    sha256 cellar: :any, arm64_golden_gate: "7c500ef26765d8fd6c119dabd99debc1057fbc8990ed6fe33f78dd23c0ffaf5f"
    sha256 cellar: :any, arm64_tahoe:       "7c500ef26765d8fd6c119dabd99debc1057fbc8990ed6fe33f78dd23c0ffaf5f"
    sha256 cellar: :any, arm64_sequoia:     "7c500ef26765d8fd6c119dabd99debc1057fbc8990ed6fe33f78dd23c0ffaf5f"
    sha256 cellar: :any, arm64_linux:       "ff591eb4cf65cf2d0114abf3a700643f824fb1053675febc6dcce44a0a333f4e"
    sha256 cellar: :any, x86_64_linux:      "ddf586e2aff0e655df87f5dafd07ac163d2c9d2025ea764c79fd337c63623ef2"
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
