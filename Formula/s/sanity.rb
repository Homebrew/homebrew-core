class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.45.0.tgz"
  sha256 "472fdec46f9b9374baf7c90d2caad63cddbc6a0a7a89899a79a9e7480762d7f7"
  license "MIT"

  bottle do
    manifest_sha256 "2a8aebd7c08dcce989ce1aeb261dbacb7d370d460dc324d8753b63200c72e084"
    sha256 cellar: :any, arm64_golden_gate: "cc053543ea5a4e3c84754e6c132004597ada97f42d70236095b81803dfdeb38c"
    sha256 cellar: :any, arm64_tahoe:       "cc053543ea5a4e3c84754e6c132004597ada97f42d70236095b81803dfdeb38c"
    sha256 cellar: :any, arm64_sequoia:     "cc053543ea5a4e3c84754e6c132004597ada97f42d70236095b81803dfdeb38c"
    sha256 cellar: :any, arm64_linux:       "5d9fdde88d6da7a50f5b9e23776379134b99ef98feb9a38072c70c793a35dfb6"
    sha256 cellar: :any, x86_64_linux:      "d0d6f5a7ae3b2be9580bbae795f3d4f024041fa31ec31f9a6dc677f46b0888c6"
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
