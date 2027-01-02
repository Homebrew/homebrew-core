class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.46.1.tgz"
  sha256 "7c7aeb90873651400d818eb955cf99ca049aaf0792a49826607b2723946c1fe4"
  license "MIT"

  bottle do
    manifest_sha256 "72c8a5f81faa9c708decc6bedb562ba36ee2aad514ddcac1489e7908344f4f7a"
    sha256 cellar: :any, arm64_golden_gate: "edaa870d292277c1af819694055f93d79e20b272caa0a1cf8db8aaa0674ed547"
    sha256 cellar: :any, arm64_tahoe:       "edaa870d292277c1af819694055f93d79e20b272caa0a1cf8db8aaa0674ed547"
    sha256 cellar: :any, arm64_sequoia:     "edaa870d292277c1af819694055f93d79e20b272caa0a1cf8db8aaa0674ed547"
    sha256 cellar: :any, arm64_linux:       "db5ef0a35a412a9887a92614de341bbac598e54bba1796bb80b6842ef9b715dd"
    sha256 cellar: :any, x86_64_linux:      "5602128801d5f5be7988614ace783a993abb5dd7dabddb73b4325cc6fb391d48"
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
