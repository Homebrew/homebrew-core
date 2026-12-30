class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.45.2.tgz"
  sha256 "60d5a95a53b82bb40c4b0edc7396ad5a4526fb5c5673194d05b7556ee0ac00f4"
  license "MIT"

  bottle do
    manifest_sha256 "48357d54c9cc15290726f22c8c02cb65136428282826c7c0208fabc56c06f6e2"
    sha256 cellar: :any, arm64_golden_gate: "1b9ab159f74ac921963c45425fe0679f30aa7f9c1d9e603fe192cc1f66ba4803"
    sha256 cellar: :any, arm64_tahoe:       "1b9ab159f74ac921963c45425fe0679f30aa7f9c1d9e603fe192cc1f66ba4803"
    sha256 cellar: :any, arm64_sequoia:     "1b9ab159f74ac921963c45425fe0679f30aa7f9c1d9e603fe192cc1f66ba4803"
    sha256 cellar: :any, arm64_linux:       "57a6f7aa36f87cacb9797f9debb69b9e6c899b460e58fdde444959dcb50e8ae7"
    sha256 cellar: :any, x86_64_linux:      "5f1de9f217d3d5b082fc58ab2f441811a3a9c0d70e621c51f9152e0d7a25a30c"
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
