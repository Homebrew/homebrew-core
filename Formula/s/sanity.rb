class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.41.0.tgz"
  sha256 "fa517e40f4b6f08dc87ee588fdf190d0fa507037dbbfa5b34aab464b346268f3"
  license "MIT"

  bottle do
    manifest_sha256 "43f1d1870976bdaf23c7789589aa914663bf6fc41fd6649a7c68bbb5c789fde0"
    sha256 cellar: :any, arm64_golden_gate: "52551057cee5eacc3c2bff8283f5ed97f8ac8e7177ee1665ead57ad839c386cb"
    sha256 cellar: :any, arm64_tahoe:       "52551057cee5eacc3c2bff8283f5ed97f8ac8e7177ee1665ead57ad839c386cb"
    sha256 cellar: :any, arm64_sequoia:     "52551057cee5eacc3c2bff8283f5ed97f8ac8e7177ee1665ead57ad839c386cb"
    sha256 cellar: :any, arm64_linux:       "7a61b8180fc40f4344ca7d353d0c101c13bdcd886ffe907b31d205b8dc109974"
    sha256 cellar: :any, x86_64_linux:      "5dc929827ce64bfb7d1ed0da1dd9058272aa0281ebd479b11d2944b4060a645e"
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
