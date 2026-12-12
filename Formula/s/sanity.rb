class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.40.1.tgz"
  sha256 "84dda263e07c1aba87e7756cececee979f793beeabfb4208f14802720f6649b1"
  license "MIT"

  bottle do
    manifest_sha256 "084caaeb7ed982ab3e46335503e454006d19837ed84d25ee83b196fba0957fec"
    sha256 cellar: :any, arm64_golden_gate: "65e1f2a5f89b369c7714ba8d312f18642fe9c449eacce3b42a84110688dfdd0d"
    sha256 cellar: :any, arm64_tahoe:       "65e1f2a5f89b369c7714ba8d312f18642fe9c449eacce3b42a84110688dfdd0d"
    sha256 cellar: :any, arm64_sequoia:     "65e1f2a5f89b369c7714ba8d312f18642fe9c449eacce3b42a84110688dfdd0d"
    sha256 cellar: :any, arm64_linux:       "aa98cb1546fbf28258ceca235727c7d0d36431722489302d09e1ed1089ed0aee"
    sha256 cellar: :any, x86_64_linux:      "4f128d941a9bdfb62ddc9ee79913bba3f28535c1b5438396e973d72fed6e1571"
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
